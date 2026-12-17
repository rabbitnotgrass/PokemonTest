#include <metal_stdlib>
#include <SwiftUI/SwiftUI.h>
using namespace metal;

// Eight distinct procedural holographic materials, modulated by view angle.
[[ stitchable ]] half4 holoFoil(
    float2 position, half4 source, float2 viewSize, float2 pointer,
    float pattern, float intensity, float textureScale, float relief, float time
) {
    float2 size = max(viewSize, float2(1.0));
    float2 uv = position / size;
    float2 tilt = (clamp(pointer, 0.0, 1.0) - 0.5) * 2.0;
    float2 p = uv - 0.5;
    float angle = atan2(p.y, p.x);
    float phase = 0.0;
    float grain = 0.0;

    if (pattern < 0.5) {
        phase = dot(uv, float2(0.78, 0.62)) * 15.0 + dot(tilt, float2(1.7, -1.3)) + time * 0.12;
        grain = 0.5 + 0.5 * sin(phase);
    } else if (pattern < 1.5) {
        phase = (uv.x * 155.0 + uv.y * 9.0 + tilt.x * 18.0) * textureScale;
        grain = pow(0.5 + 0.5 * cos(phase), 7.0);
    } else if (pattern < 2.5) {
        phase = (uv.x * 43.0 + tilt.x * 5.0 + sin(uv.y * 7.0) * 0.12) * textureScale;
        grain = pow(0.5 + 0.5 * cos(phase), 5.0);
    } else if (pattern < 3.5) {
        float a = sin((uv.x + uv.y * 0.32 + tilt.x * 0.08) * 105.0 * textureScale);
        float b = sin((uv.y - uv.x * 0.32 + tilt.y * 0.08) * 105.0 * textureScale);
        grain = pow(abs(a * b), 1.8);
        phase = (a + b) * 2.0 + time * 0.08;
    } else if (pattern < 4.5) {
        float2 cell = uv * (17.0 * textureScale);
        float2 gv = fract(cell) - 0.5;
        float2 id = floor(cell);
        float seed = fract(sin(dot(id, float2(127.1, 311.7))) * 43758.5453);
        float edge = abs(length(gv) - (0.22 + seed * 0.18));
        grain = 1.0 - smoothstep(0.012, 0.055, edge);
        phase = seed * 6.2831 + dot(tilt, float2(1.2, -0.8));
    } else if (pattern < 5.5) {
        float2 cell = uv * (68.0 * textureScale);
        float2 id = floor(cell);
        float2 local = fract(cell) - 0.5;
        float seed = fract(sin(dot(id, float2(127.1, 311.7))) * 43758.5453);
        float radius = 0.035 + seed * 0.12;
        grain = (1.0 - smoothstep(radius, radius + 0.035, length(local))) * step(0.78, seed);
        phase = seed * 6.2831 + time * (0.8 + seed);
    } else if (pattern < 6.5) {
        float2 focus = float2(0.48, 0.42) + tilt * 0.13;
        float radius = length((uv - focus) * float2(1.0, 1.35));
        phase = radius * 82.0 * textureScale - time * 0.55;
        grain = pow(0.5 + 0.5 * cos(phase), 4.0);
    } else {
        float sweep = uv.x * 0.72 + uv.y * 0.28 + tilt.x * 0.23 - tilt.y * 0.12;
        float slit = exp(-pow((sweep - 0.5) * 11.0, 2.0));
        phase = angle * 2.0 + sweep * 26.0 + time * 0.18;
        grain = slit * (0.35 + 0.65 * (0.5 + 0.5 * sin(phase)));
    }

    float spectralPhase = phase * 0.075 + uv.x * 0.52 + uv.y * 0.36 + dot(tilt, float2(0.19, -0.16));
    float3 spectrum = 0.5 + 0.5 * cos(6.2831853 * (spectralPhase + float3(0.0, 0.67, 0.33)));
    float2 lightVector = normalize(float2(0.35 + tilt.x, -0.45 + tilt.y));
    float specular = pow(max(0.0, dot(normalize(float3(p.x, -p.y, 0.72)),
                                      normalize(float3(lightVector, 0.9)))), mix(8.0, 42.0, relief));
    float directional = 0.35 + 0.65 * max(0.0, dot(float2(0.001, 1.0),
                                                   normalize(float2(tilt.x + 0.15, tilt.y + 0.35))));
    float foil = clamp((0.12 + grain * 0.72 + specular * relief * 0.55) * intensity * directional, 0.0, 1.25);
    float3 rgb = spectrum * foil + float3(1.0) * specular * relief * 0.32;
    float alpha = clamp((0.10 + grain * 0.32 + specular * 0.16) * intensity, 0.0, 0.62);
    return half4(half3(clamp(rgb, 0.0, 1.0)), source.a * half(alpha));
}
