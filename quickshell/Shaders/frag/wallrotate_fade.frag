#version 450

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(binding = 1) uniform sampler2D source1;
layout(binding = 2) uniform sampler2D source2;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;
    float fit;
    float imageWidth1;
    float imageHeight1;
    float imageWidth2;
    float imageHeight2;
    float screenWidth;
    float screenHeight;
} ubuf;

vec4 sampleImage(sampler2D tex, vec2 uv, float w, float h) {
    vec2 screen = vec2(ubuf.screenWidth, ubuf.screenHeight);
    vec2 image = vec2(w, h);
    float scale = ubuf.fit > 0.5 ? min(screen.x / w, screen.y / h) : max(screen.x / w, screen.y / h);
    vec2 offset = (screen - image * scale) * 0.5;
    vec2 p = (uv * screen - offset) / (image * scale);
    if (p.x < 0.0 || p.x > 1.0 || p.y < 0.0 || p.y > 1.0)
        return vec4(0.0, 0.0, 0.0, 1.0);
    return texture(tex, p);
}

vec3 toLinear(vec3 c) {
    return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

vec3 toSrgb(vec3 c) {
    return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, c));
}

void main() {
    vec4 a = sampleImage(source1, qt_TexCoord0, ubuf.imageWidth1, ubuf.imageHeight1);
    vec4 b = sampleImage(source2, qt_TexCoord0, ubuf.imageWidth2, ubuf.imageHeight2);
    vec3 c = toSrgb(mix(toLinear(a.rgb), toLinear(b.rgb), ubuf.progress));
    fragColor = vec4(c, 1.0) * ubuf.qt_Opacity;
}
