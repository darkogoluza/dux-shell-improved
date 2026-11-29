.pragma library

function strength(value) {
    const number = Number(value);
    return Number.isFinite(number) ? Math.max(0, Math.min(100, number)) : 0;
}

function track(previous, x, y, time) {
    if (!previous)
        return {x: x, y: y, time: time, speed: 0, vx: 0, vy: 0};
    const elapsed = Math.max(1, time - previous.time);
    const vx = (x - previous.x) / elapsed;
    const vy = (y - previous.y) / elapsed;
    return {x: x, y: y, time: time, speed: previous.speed * 0.5 + Math.hypot(vx, vy) * 0.5, vx: previous.vx * 0.5 + vx * 0.5, vy: previous.vy * 0.5 + vy * 0.5};
}

// edge: "top", "bottom", "left" or "right"; px per ms toward that screen edge.
function approachSpeed(state, edge) {
    if (!state)
        return 0;
    switch (edge) {
    case "top":
        return -state.vy;
    case "bottom":
        return state.vy;
    case "left":
        return -state.vx;
    case "right":
        return state.vx;
    }
    return 0;
}

// Stronger approach settings open on slower movement toward the edge; 0 turns it off.
function approaching(state, edge, value) {
    const level = strength(value);
    return level > 0 && approachSpeed(state, edge) > 3 - 2.6 * level / 100;
}

// Share of magnification to drop while the pointer moves fast.
function speedDamping(speed, damping) {
    return 0.85 * strength(damping) / 100 * Math.min(1, Math.max(0, speed) / 2);
}

// Raw movement into the edge; positive while pushing against it.
function pushInto(dx, dy, edge) {
    switch (edge) {
    case "top":
        return -dy;
    case "bottom":
        return dy;
    case "left":
        return -dx;
    case "right":
        return dx;
    }
    return 0;
}

// px of raw push needed to reveal; 0 strength turns it off.
function pushThreshold(value) {
    const level = strength(value);
    return level > 0 ? 400 - 3.5 * level : Infinity;
}

function trace(enabled, source, state, decision) {
    if (enabled && state)
        console.info(`pointer-intent ${source}: ${decision} speed=${state.speed.toFixed(2)} vx=${state.vx.toFixed(2)} vy=${state.vy.toFixed(2)}`);
}

function tooFast(state) {
    return !!state && state.speed > 1;
}
