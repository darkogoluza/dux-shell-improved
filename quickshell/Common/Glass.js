.pragma library

var SURFACES = ["dock", "island", "satellites", "popups"];
var COLOR_ROLES = ["primary", "secondary", "tertiary", "surfaceText", "outline"];

// Each value is [default, minimum, maximum]; colors are Theme role names.
var NUMBERS = {
    tintTop: [0.10, 0, 1],
    tintBottom: [0.02, 0, 1],
    outlineWidth: [1, 0, 4],
    outlineTop: [0.35, 0, 1],
    outlineBottom: [0.08, 0, 1],
    innerGlow: [0.15, 0, 1],
    highlight: [0.4, 0, 1],
    innerShadow: [0.2, 0, 1],
    noise: [0, 0, 1],
    sheen: [0, 0, 1]
};
var COLORS = {
    tint: "primary",
    outlineColor: "surfaceText"
};

function number(value, spec) {
    const parsed = Number(value);
    return Number.isFinite(parsed) ? Math.max(spec[1], Math.min(spec[2], parsed)) : spec[0];
}

function defaults() {
    const style = {};
    for (const key in NUMBERS)
        style[key] = NUMBERS[key][0];
    for (const key in COLORS)
        style[key] = COLORS[key];
    return style;
}

function merge(style, layer) {
    if (!layer || typeof layer !== "object")
        return style;
    for (const key in NUMBERS) {
        if (layer[key] !== undefined)
            style[key] = number(layer[key], NUMBERS[key]);
    }
    for (const key in COLORS) {
        if (COLOR_ROLES.indexOf(layer[key]) >= 0)
            style[key] = layer[key];
    }
    return style;
}

function values(base, surfaces, target) {
    return merge(merge(defaults(), base), target === "all" ? null : surfaces?.[target]);
}

function resolve(enabled, base, surfaces, surface) {
    if (enabled !== true || SURFACES.indexOf(surface) < 0)
        return null;
    const override = surfaces && typeof surfaces === "object" ? surfaces[surface] : null;
    if (override?.enabled === false)
        return null;
    return merge(merge(defaults(), base), override);
}

// Writes one key for "all" or a surface; a surface value equal to the shared one drops the override.
function withValue(base, surfaces, target, key, value) {
    if (target === "all")
        return {base: Object.assign({}, base, {[key]: value}), surfaces: surfaces};
    const shared = merge(defaults(), base)[key];
    const current = Object.assign({}, surfaces?.[target]);
    if (value === shared)
        delete current[key];
    else
        current[key] = value;
    return {base: base, surfaces: Object.assign({}, surfaces, {[target]: current})};
}
