import assert from "node:assert/strict";
import test from "node:test";
import { loadScript } from "./qml-script.mjs";

const intent = loadScript(new URL("../Common/PointerIntent.js", import.meta.url));

function sweep(points) {
    return points.reduce((state, [x, t]) => intent.track(state, x, 0, t), null);
}

test("a fast pass along the edge is a flick, a slow stop is not", () => {
    const flick = sweep([[0, 0], [40, 10], [80, 20], [120, 30]]);
    const settle = sweep([[0, 0], [2, 10], [3, 20], [3, 30]]);
    assert.equal(intent.tooFast(flick), true);
    assert.equal(intent.tooFast(settle), false);
});

test("only movement toward the dock's edge counts as an approach", () => {
    const down = [[0, 0], [0, 30, 10], [0, 60, 20]].reduce((s, [x, y = 0, t = 0]) => intent.track(s, x, y, t), null);
    assert.equal(intent.approaching(down, "bottom", 50), true);
    assert.equal(intent.approaching(down, "bottom", 0), false);
    assert.equal(intent.approaching(down, "bottom", 10), false);
    assert.equal(intent.approaching(down, "top", 100), false);
    assert.equal(intent.approaching(down, "left", 100), false);
});

test("speed damping grows with speed and strength but never removes magnification", () => {
    assert.equal(intent.speedDamping(5, 0), 0);
    assert.equal(intent.speedDamping(0, 100), 0);
    assert.ok(intent.speedDamping(1, 100) < intent.speedDamping(3, 100));
    assert.ok(intent.speedDamping(99, 100) < 1);
});

test("push counts only movement into the dock's edge, and 0 strength never reveals", () => {
    assert.equal(intent.pushInto(0, 5, "bottom"), 5);
    assert.equal(intent.pushInto(0, 5, "top"), -5);
    assert.equal(intent.pushInto(-4, 0, "left"), 4);
    assert.equal(intent.pushThreshold(0), Infinity);
    assert.ok(intent.pushThreshold(100) < intent.pushThreshold(10));
});
