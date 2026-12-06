import assert from "node:assert/strict";
import test from "node:test";
import { loadScript } from "./qml-script.mjs";

const docks = loadScript(new URL("../Common/settings/DockConfig.js", import.meta.url));

test("new dock numbers fall back or clamp to their ranges", () => {
    const cases = [
        [{}, 250, 0],
        [{ hideDelay: 900, shadowStrength: 40 }, 900, 40],
        [{ hideDelay: -5, shadowStrength: 250 }, 0, 100],
        [{ hideDelay: 99999, shadowStrength: "x" }, 3000, 0]
    ];
    for (const [config, hideDelay, shadowStrength] of cases) {
        const [dock] = docks.normalize([Object.assign({ id: "d" }, config)], {});
        const [extreme] = docks.normalize([{ id: "d", revealStrip: 0, revealApproach: 100, hoverReach: 199, magnificationSpeedDamping: -1 }], {});
        assert.deepEqual([extreme.revealStrip, docks.revealStrip(extreme), extreme.hoverReach, extreme.magnificationSpeedDamping], [undefined, 32, 96, 0]);
        assert.deepEqual([dock.hideDelay, dock.shadowStrength], [hideDelay, shadowStrength], JSON.stringify(config));
    }
});
