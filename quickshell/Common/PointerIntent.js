.pragma library

function strength(value) {
    const number = Number(value);
    return Number.isFinite(number) ? Math.max(0, Math.min(100, number)) : 0;
}

function dwellMs(value) {
    return Math.round(strength(value) * 4);
}

// px per ms; stronger intent tolerates less speed along the edge.
function maxSpeed(value) {
    return 3 - 2.5 * strength(value) / 100;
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

function approaching(state, edge) {
    return approachSpeed(state, edge) > 0.8;
}

// Share of magnification to drop while the pointer moves fast.
function speedDamping(speed, damping) {
    return 0.85 * strength(damping) / 100 * Math.min(1, Math.max(0, speed) / 2);
}

function tooFast(state, value) {
    return !!state && state.speed > maxSpeed(value);
}
