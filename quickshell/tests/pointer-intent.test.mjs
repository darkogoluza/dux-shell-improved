import assert from "node:assert/strict";
import test from "node:test";
import { loadScript } from "./qml-script.mjs";

const intent = loadScript(new URL("../Common/PointerIntent.js", import.meta.url));

function sweep(points) {
    return points.reduce((state, [x, t]) => intent.track(state, x, 0, t), null);
}

test("a fast pass along the edge is a flick, a slow stop is intent", () => {
    const flick = sweep([[0, 0], [40, 10], [80, 20], [120, 30]]);
    const settle = sweep([[0, 0], [2, 10], [3, 20], [3, 30]]);
    for (const strength of [20, 50, 100]) {
        assert.equal(intent.tooFast(flick, strength), true, `flick at ${strength}`);
        assert.equal(intent.tooFast(settle, strength), false, `settle at ${strength}`);
    }
});

test("strength scales the dwell and clamps bad input", () => {
    assert.deepEqual([0, 50, 100, 400, -5, "x"].map(intent.dwellMs), [0, 200, 400, 400, 0, 0]);
    assert.ok(intent.maxSpeed(100) < intent.maxSpeed(0));
});

test("only movement toward the dock's edge counts as an approach", () => {
    const down = [[0, 0], [0, 30, 10], [0, 60, 20]].reduce((s, [x, y = 0, t = 0]) => intent.track(s, x, y, t), null);
    assert.equal(intent.approaching(down, "bottom"), true);
    assert.equal(intent.approaching(down, "top"), false);
    assert.equal(intent.approaching(down, "left"), false);
});

test("speed damping grows with speed and strength but never removes magnification", () => {
    assert.equal(intent.speedDamping(5, 0), 0);
    assert.equal(intent.speedDamping(0, 100), 0);
    assert.ok(intent.speedDamping(1, 100) < intent.speedDamping(3, 100));
    assert.ok(intent.speedDamping(99, 100) < 1);
});
