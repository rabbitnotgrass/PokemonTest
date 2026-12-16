#include <metal_stdlib>
using namespace metal;

// Angle-reactive holographic foil with diagonal interference bands,
// a moving specular hotspot and fine diffraction texture.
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
    float2 uv = position / max(size, float2(1.0));
    float2 pointer = clamp(float2(pointerX, pointerY), float2(0.0), float2(1.0));

    float2 view = (pointer - 0.5) * 2.0;
    float diagonal = uv.x * 0.78 + uv.y * 0.46;
    float tiltShift = dot(view, float2(0.58, -0.44));
    float sweep = diagonal + tiltShift + phase * 0.16;

    // Prismatic spectrum.
    float hue = fract(sweep * 1.35 + 0.08);
    float h = hue * 6.0;
    float c = 0.58;
    float x = c * (1.0 - abs(fmod(h, 2.0) - 1.0));
    float3 rainbow;
    if (h < 1.0) rainbow = float3(c, x, 0.0);
    else if (h < 2.0) rainbow = float3(x, c, 0.0);
    else if (h < 3.0) rainbow = float3(0.0, c, x);
    else if (h < 4.0) rainbow = float3(0.0, x, c);
    else if (h < 5.0) rainbow = float3(x, 0.0, c);
    else rainbow = float3(c, 0.0, x);

    // Narrow interference bands resemble a physical diffraction foil.
    float bandWave = sin((sweep * 25.0) + sin(uv.y * 5.0 + phase * 6.28318) * 1.25);
    float bands = pow(0.5 + 0.5 * bandWave, 3.2);
    float fineLines = 0.5 + 0.5 * sin((uv.x * 92.0 - uv.y * 54.0) + phase * 3.0);

    // Specular highlight follows the touch point and stretches along a diagonal.
    float2 delta = uv - pointer;
    float2 axis = float2(delta.x * 0.78 + delta.y * 0.42,
                         -delta.x * 0.42 + delta.y * 0.78);
    float hotspot = exp(-dot(axis * float2(3.8, 1.9), axis * float2(3.8, 1.9)));
    float streak = exp(-abs(axis.y + 0.12) * (interacting > 0.5 ? 16.0 : 12.0));

    float shimmer = 0.5 + 0.5 * sin((uv.x * 17.0 + uv.y * 23.0) + phase * 6.28318);
    // Keep the foil subtle: it modulates the subject image itself instead of
    // drawing a translucent sheet over the entire card.
    float intensity = interacting > 0.5 ? 1.0 : 0.52;

    // Stronger prismatic color and a broader specular sweep make the foil
    // clearly visible on the character while keeping the source artwork readable.
    float3 foil = rainbow * (0.18 + bands * 0.28 + fineLines * 0.035);
    foil += float3(1.0, 0.98, 0.94) * (hotspot * 0.42 + streak * 0.085);
    foil += rainbow * shimmer * 0.055;

    float lightAmount = (0.055 + bands * 0.085 + hotspot * 0.22 + streak * 0.04)
        * intensity;
    lightAmount = clamp(lightAmount, 0.0, 0.30);

    // Preserve the original image alpha so transparent areas stay transparent.
    half3 litColor = clamp(currentColor.rgb + half3(foil * lightAmount), half3(0.0), half3(1.0));
    return half4(litColor, currentColor.a);
}
