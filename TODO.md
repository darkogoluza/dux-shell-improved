# Fork TODO

Base: v2.2-beta. Prefer plugins on the 2.2 API over fork code, so rebases onto upstream stay small.

## 1. Notifications

- [x] Burst limit and time window (built-in: per app, extra ones skip the popup but stay in history; default off)
- [x] Calls as a live island takeover with answer / decline chips
- [x] Decide: should interceptors run when a user rule matches (setting, default: user rules win)

## 2. Config

- [x] "Satellites restart island timer" toggle
- [ ] Island and satellites: fade time (branch `3-island-bar-independent-fade-timers-for-island-satellites`, not merged)

## 3. Icons

- [x] Fork `dux-qml-common` and point the submodule at the fork (needed before changing `DIcon`)
- [x] Icon override folder: `~/.config/dms/icons/<name>.svg` replaces that `DIcon` glyph everywhere, recolored to the theme; folder read once and watched, no per-icon file checks
- [x] Optional `<name>-filled.svg` for the filled state, cross-faded like the font
- [x] List the icon names in use (IPC or a small Settings page) so users know what to name their files

## 4. Upstream

- [ ] Sync fork with upstream DankMaterialShell (AvengeMedia/DankMaterialShell) and resolve merge conflicts (fork point: upstream `f23d5ada`, 2026-11-28)

## 5. Polish

- [x] Glass for an island embedded in the bar band (the bar paints that strip)

## Notes

- Decided against: push to reveal (Rest to reveal covers it), full-screen pointer tracking (idle CPU, evdev needs the `input` group), global animation multiplier (upstream has motion speed), global paddings (upstream has compositor gaps)
- Reverted: island plugins, island plugin faces and shared designs, per-source show mode / priority / order, one at a time mode, island "Ignore quick passes"; back to upstream's island
- Wallrotate deps (Fedora): awww + mpvpaper via `sudo dnf copr enable pm4rcin/Hyprland && sudo dnf install awww mpvpaper` (that COPR also ships Hyprland). Natural blend needs full ffmpeg with libx264 from RPM Fusion, not ffmpeg-free: `sudo dnf install https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm && sudo dnf swap ffmpeg-free ffmpeg --allowerasing`. Check: `ffmpeg -hide_banner -encoders | grep libx264rgb`; without it the blend falls back to a plain awww fade

## Already in 2.2 (reuse)

- Island push: `dms ipc call islandActivity publish <source> <id> <json>`
- Plugin island renderers: `IslandActivityService.registerRenderer`
- Notification interceptors: `NotificationInterceptorService.register` (can drop, mute popup, hide, publish activity)
- Island spring, corners, colors, per-source overrides, hover delays, home layout, satellites
- Dock magnify (scale, profile), widget `attachedContent` panels
- `BackdropBlur`, blur layers, outline opacity

## Done

- [x] Dock: plugin `dockHover` effects (offset, scale, rotation, highlight) with a per-dock picker
- [x] Dock: hide delay, shadow, hover reach, reveal strip, rest to reveal, open on fast approach, calmer magnification on fast moves
- [x] Bar hover popouts: "Ignore quick passes"; `PointerIntent.js` with tests; `DMS_POINTER_INTENT_LOG=1`
- [x] Island: notch width slider
- [x] Icons: live reload of the icons folder, theme colour tint
- [x] Wallpaper: Go wallrotate engine in core with profile rotation (settings card, IPC)
- [x] Glass look: `GlassSurface` + `glass.frag` on dock, island, satellites, popups, connected mode, light themes (Interface style → Glass look)
