#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uCenter;
uniform float uWidth;
uniform float uHeight;
uniform float uLift;
uniform vec3 uSurface;
uniform float uRefractiveIndex;
uniform float uCenterZoom;
uniform float uEdgeWidth;
uniform float uEdgeDisplacement;
uniform float uDispersion;
uniform sampler2D uTabs;
out vec4 fragColor;

vec4 tab(vec2 point) {
    vec2 uv = point / uSize;
    if (uv.y < 0.0 || uv.y > 1.0 || uv.x < 0.0 || uv.x > 1.0) return vec4(0.0);
    return texture(uTabs, uv);
}

void main() {
    vec2 pos = FlutterFragCoord().xy;
    vec2 p = pos - vec2(uCenter, uSize.y * 0.5);
    float radius = min(uWidth, uHeight) * 0.5;
    float axis = max(0.0, uWidth * 0.5 - radius);
    vec2 q = p - vec2(clamp(p.x, -axis, axis), 0.0);
    float depth = radius - length(q);
    vec2 normal = q / max(length(q), 0.001);
    // Approximate the bend with 1 - 1/n, normalized to the original lens
    // at n = 1.5. An index of 1 leaves the texture unchanged.
    float bend = 3.0 * (1.0 - 1.0 / max(1.0, uRefractiveIndex)) * uLift;
    float rim = uEdgeWidth > 0.0
        ? (1.0 - smoothstep(0.0, uEdgeWidth, depth)) * bend
        : 0.0;
    vec4 color = tab(pos);
    if (depth > 0.0) {
        vec2 samplePos = pos - p * min(uCenterZoom * bend, 0.99)
            - normal * (uEdgeDisplacement * rim);
        vec4 glass = tab(samplePos);
        if (rim > 0.001 && uDispersion > 0.0) {
            vec2 split = normal * (uDispersion * rim);
            vec4 red = tab(samplePos - split);
            vec4 blue = tab(samplePos + split);
            float a = max(glass.a, max(red.a, blue.a));
            vec3 gap = vec3(a) - vec3(red.a, glass.a, blue.a);
            vec3 rgb = vec3(red.r, glass.g, blue.b) + uSurface * gap;
            glass = mix(glass, vec4(rgb, a), 0.95);
        }
        color = mix(color, glass, smoothstep(0.0, 1.2, depth));
    }
    fragColor = color;
}
