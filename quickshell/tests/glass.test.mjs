import assert from "node:assert/strict";
import test from "node:test";
import { loadScript } from "./qml-script.mjs";

const glass = loadScript(new URL("../Common/Glass.js", import.meta.url));
const plain = value => JSON.parse(JSON.stringify(value));

test("surface overrides win over the shared style, which wins over defaults", () => {
    const base = { highlight: 0.8, tint: "tertiary", noise: 7 };
    const surfaces = { dock: { highlight: 0.1, tint: "#ff0000" }, popups: { enabled: false } };
    const dock = glass.resolve(true, base, surfaces, "dock");
    assert.deepEqual([dock.highlight, dock.tint, dock.noise, dock.outlineWidth], [0.1, "tertiary", 1, 1]);
    assert.equal(glass.resolve(true, base, surfaces, "island").highlight, 0.8);
    assert.equal(glass.resolve(true, base, surfaces, "popups"), null);
    assert.equal(glass.resolve(false, base, surfaces, "dock"), null);
    assert.equal(glass.resolve(true, base, surfaces, "bar"), null);
});

test("writing a surface value equal to the shared one removes the override", () => {
    const set = glass.withValue({ sheen: 0.5 }, {}, "dock", "sheen", 0.2);
    assert.deepEqual(plain(set.surfaces), { dock: { sheen: 0.2 } });
    const back = glass.withValue(set.base, set.surfaces, "dock", "sheen", 0.5);
    assert.deepEqual(plain(back.surfaces), { dock: {} });
    assert.deepEqual(plain(glass.withValue({}, {}, "all", "noise", 0.3).base), { noise: 0.3 });
});

test("turning a surface back on removes its enabled override", () => {
    const off = glass.withValue({}, {}, "island", "enabled", false);
    assert.equal(glass.resolve(true, off.base, off.surfaces, "island"), null);
    const on = glass.withValue(off.base, off.surfaces, "island", "enabled", undefined);
    assert.notEqual(glass.resolve(true, on.base, on.surfaces, "island"), null);
    assert.equal(glass.values({ noise: 0.4 }, { dock: { noise: 0.9 } }, "all").noise, 0.4);
});
