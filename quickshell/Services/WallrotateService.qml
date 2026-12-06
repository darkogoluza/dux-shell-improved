pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Services

Singleton {
    id: root

    readonly property var log: Log.scoped("WallrotateService")

    readonly property bool available: DMSService.capabilities.includes("wallrotate")
    property var engineState: ({})
    readonly property bool drawing: available && !!engineState.drawing
    readonly property var wallpapers: engineState.wallpapers ?? []
    readonly property var fade: available ? engineState.fade ?? null : null
    property real _lastFadeSeq: 0
    property real _lastPickSeq: -1

    readonly property var config: ConfigProfileService.ready ? {
        "enabled": SettingsData.wallrotateEnabled,
        "intervalHours": SettingsData.wallrotateIntervalHours,
        "activeProfile": ConfigProfileService.activeProfileId,
        "profiles": _knownProfiles(SettingsData.wallrotateProfiles, ConfigProfileService.profiles),
        "gpuFade": true
    } : null

    onConfigChanged: {
        pushConfig();
        _syncWallpaper();
    }

    Connections {
        target: DMSService

        function onWallrotateStateUpdate(data) {
            if (!data)
                return;
            root.engineState = data;
            const seq = data.pickSeq || 0;
            if (root._lastPickSeq < 0) {
                root._lastPickSeq = seq;
                root.pushConfig();
            } else if (seq > root._lastPickSeq) {
                root._lastPickSeq = seq;
                root._applyPick(data.pickProfile);
            }
            root._syncWallpaper();
        }

        function onSubscribeConnectedChanged() {
            if (!DMSService.subscribeConnected)
                root._lastPickSeq = -1;
        }
    }

    function _knownProfiles(stored, profiles) {
        const out = {};
        for (const p of profiles) {
            if (stored?.[p.id])
                out[p.id] = stored[p.id];
        }
        return out;
    }

    function pushConfig() {
        if (!available || !config || _lastPickSeq < 0)
            return;
        DMSService.sendRequest("wallrotate.setConfig", {
            "config": config
        }, null);
    }

    function fadeFinished(seq, ok) {
        if (!seq || seq <= _lastFadeSeq)
            return;
        _lastFadeSeq = seq;
        DMSService.sendRequest("wallrotate.fadeDone", {
            "seq": seq,
            "ok": ok
        }, null);
    }

    function _applyPick(id) {
        if (!id || id === ConfigProfileService.activeProfileId)
            return;
        if (!ConfigProfileService.activate(id))
            log.warn("Failed to apply rotated profile", id);
    }

    function _syncWallpaper() {
        const file = engineState.file || "";
        if (!drawing || !file || !config || engineState.profile !== config.activeProfile || SessionData.wallpaperPath === file)
            return;
        SessionData.setWallpaper(file);
    }

    function profileSettings(id) {
        return SettingsData.wallrotateProfiles?.[id] ?? {};
    }

    function setProfileSettings(id, changes) {
        const next = Object.assign({}, SettingsData.wallrotateProfiles);
        next[id] = Object.assign({}, next[id], changes);
        SettingsData.set("wallrotateProfiles", next);
    }

    function rotating() {
        return ConfigProfileService.profiles.filter(p => profileSettings(p.id).rotate);
    }

    function statusText() {
        const s = engineState;
        const lines = [];
        const profile = ConfigProfileService.activeProfile;
        if (SettingsData.wallrotateEnabled) {
            const next = s.nextRotation ? new Date(s.nextRotation).toLocaleString(Qt.locale(), "yyyy-MM-dd HH:mm") : "-";
            lines.push("rotation: on, every " + SettingsData.wallrotateIntervalHours + "h, next " + next + ", round " + (s.roundShown || 0) + "/" + (s.roundTotal || 0));
        } else {
            lines.push("rotation: off");
        }
        lines.push("profiles: " + (rotating().map(p => p.name).join(", ") || "-"));
        lines.push("profile: " + (profile ? profile.name : "-"));
        lines.push("wallpaper: " + (s.drawing ? s.wallpaper + " (" + s.file + ")" : "DMS draws its own"));
        if (s.missing?.length)
            lines.push("missing: " + s.missing.join(", "));
        if (s.error)
            lines.push("error: " + s.error);
        return lines.join("\n");
    }

    IpcHandler {
        target: "wallrotate"

        function status(): string {
            if (!root.available)
                return "ERROR: DMS service is not connected";
            return root.statusText();
        }

        function enable(): string {
            SettingsData.set("wallrotateEnabled", true);
            return "SUCCESS: Profile rotation on";
        }

        function disable(): string {
            SettingsData.set("wallrotateEnabled", false);
            return "SUCCESS: Profile rotation off";
        }

        function next(): string {
            if (!root.available)
                return "ERROR: DMS service is not connected";
            if (!SettingsData.wallrotateEnabled)
                return "ERROR: Profile rotation is off";
            if (!root.rotating().length)
                return "ERROR: No profile takes part in the rotation";
            DMSService.sendRequest("wallrotate.next", {}, null);
            return "SUCCESS: Picking the next profile";
        }

        function wallpapers(): string {
            return root.wallpapers.join("\n");
        }
    }
}
