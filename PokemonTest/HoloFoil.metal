#include <metal_stdlib>
using namespace metal;

// SwiftUI stitchable shader for a view-angle-driven holographic foil.
// Arguments are supplied from HoloCardView.holoOverlay.
[[ stitchable ]] half4 holoFoil(
    float2 position,
    half4 currentColor,
    float sizeX,
    float sizeY,
    float pointerX,
    float pointerY,
    float phase,
    float interacting
) {
    float2 size = float2(sizeX, sizeY);
    float2 pointer = float2(pointerX, pointerY);
    float2 uv = position / max(size, float2(1.0));
    float2 p = clamp(pointer, float2(0.0), float2(1.0));

    float angle = uv.x * 1.25 + uv.y * 0.82
        + (p.x - 0.5) * 0.75
        - (p.y - 0.5) * 0.42
        + phase * 0.22;

    float hue = fract(angle);
    float h = hue * 6.0;
    float c = 0.72;
    float x = c * (1.0 - abs(fmod(h, 2.0) - 1.0));
    float3 rgb;

    if (h < 1.0) rgb = float3(c, x, 0.0);
    else if (h < 2.0) rgb = float3(x, c, 0.0);
    else if (h < 3.0) rgb = float3(0.0, c, x);
    else if (h < 4.0) rgb = float3(0.0, x, c);
    else if (h < 5.0) rgb = float3(x, 0.0, c);
    else rgb = float3(c, 0.0, x);

    float2 lightVector = uv - p;
    float distanceToLight = length(lightVector);
    float specular = exp(-distanceToLight * (interacting > 0.5 ? 7.0 : 4.0));
    float bands = 0.5 + 0.5 * sin((uv.x * 31.0 + uv.y * 19.0) + phase * 6.28318);
    float grain = 0.5 + 0.5 * sin(dot(uv * size, float2(0.73, 1.17)));

    float alpha = (0.10 + bands * 0.10 + specular * 0.38 + grain * 0.035)
        * (interacting > 0.5 ? 1.0 : 0.72);

    float3 color = rgb * (0.48 + bands * 0.28) + float3(specular * 0.72);
    return half4(half3(color), half(clamp(alpha, 0.0, 0.82)));
}
