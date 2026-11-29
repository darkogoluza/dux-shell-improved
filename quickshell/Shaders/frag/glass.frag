#version 450

// Glass overlay drawn on top of a surface fill: tint gradient, gradient outline,
// inner glow line, top highlight, inner shadow, noise and a static sheen band.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float widthPx;
    float heightPx;
    vec4 radii;         // br, tr, bl, tl
    vec4 tintColor;     // straight rgb, a unused
    vec4 outlineColor;  // straight rgb, a unused
    vec4 lightColor;    // straight rgb, a unused
    vec4 shadeColor;    // straight rgb, a unused
    vec4 tint;          // x top alpha, y bottom alpha
    vec4 outline;       // x width px, y top alpha, z bottom alpha, w inner glow
    vec4 light;         // x highlight, y inner shadow, z noise, w sheen
} ubuf;

float sdRoundBox(vec2 p, vec2 b, vec4 r) {
    r.xy = (p.x > 0.0) ? r.xy : r.zw;
    r.x = (p.y > 0.0) ? r.x : r.y;
    vec2 q = abs(p) - b + r.x;
    return min(max(q.x, q.y), 0.0) + length(max(q, vec2(0.0))) - r.x;
}

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

vec4 over(vec4 dst, vec3 rgb, float a) {
    a = clamp(a, 0.0, 1.0);
    return vec4(rgb * a + dst.rgb * (1.0 - a), a + dst.a * (1.0 - a));
}

void main() {
    vec2 size = vec2(ubuf.widthPx, ubuf.heightPx);
    vec2 px = qt_TexCoord0 * size;
    vec2 halfSize = size * 0.5;
    vec4 r = min(ubuf.radii, vec4(min(halfSize.x, halfSize.y)));
    float d = sdRoundBox(px - halfSize, halfSize, r);
    float depth = -d;
    float fw = max(fwidth(d), 1e-4);
    float cov = 1.0 - smoothstep(-fw, fw, d);
    float v = clamp(px.y / max(size.y, 1.0), 0.0, 1.0);

    vec4 col = vec4(0.0);
    col = over(col, ubuf.tintColor.rgb, mix(ubuf.tint.x, ubuf.tint.y, v));

    float shade = ubuf.light.y * (1.0 - smoothstep(0.0, 14.0, depth)) * (1.0 - 0.6 * v);
    col = over(col, ubuf.shadeColor.rgb, shade * 0.6);

    float top = 1.0 - smoothstep(0.0, 0.35, v);
    float highlight = ubuf.light.x * (1.0 - smoothstep(0.0, 1.5, abs(depth - ubuf.outline.x - 0.75))) * top;
    col = over(col, ubuf.lightColor.rgb, highlight);

    float glow = ubuf.outline.w * (1.0 - smoothstep(0.0, 1.0, abs(depth - ubuf.outline.x - 1.5)));
    col = over(col, ubuf.outlineColor.rgb, glow);

    float band = smoothstep(-fw, fw, depth) - smoothstep(ubuf.outline.x - fw, ubuf.outline.x + fw, depth);
    col = over(col, ubuf.outlineColor.rgb, band * mix(ubuf.outline.y, ubuf.outline.z, v) * step(0.001, ubuf.outline.x));

    float diagonal = (px.x + px.y) / max(size.x + size.y, 1.0);
    float sheen = ubuf.light.w * 0.18 * exp(-pow((diagonal - 0.3) / 0.07, 2.0));
    col = over(col, ubuf.lightColor.rgb, sheen);

    float grain = (hash(floor(px)) - 0.5) * ubuf.light.z * 0.12;
    col = over(col, grain > 0.0 ? ubuf.lightColor.rgb : ubuf.shadeColor.rgb, abs(grain));

    fragColor = col * cov * ubuf.qt_Opacity;
}
