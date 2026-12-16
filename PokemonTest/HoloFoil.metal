#include <metal_stdlib>
using namespace metal;

// Stronger holographic lighting for transparent character artwork.
// The source alpha is preserved so the effect never spills into transparent pixels.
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

    // Tilt changes the direction of the holographic reflection.
    float diagonal = uv.x * 0.78 + uv.y * 0.46;
    float tiltShift = dot(view, float2(0.58, -0.44)) * 0.28;
    float sweep = diagonal + tiltShift + phase * 0.22;

    // Saturated prismatic spectrum.
    float hue = fract(sweep * 1.15 + 0.08);
    float h = hue * 6.0;
    float c = 0.82;
    float x = c * (1.0 - abs(fmod(h, 2.0) - 1.0));
    float3 rainbow;
    if (h < 1.0) rainbow = float3(c, x, 0.04);
    else if (h < 2.0) rainbow = float3(x, c, 0.04);
    else if (h < 3.0) rainbow = float3(0.04, c, x);
    else if (h < 4.0) rainbow = float3(0.04, x, c);
    else if (h < 5.0) rainbow = float3(x, 0.04, c);
    else rainbow = float3(c, 0.04, x);

    // Broad luminous foil bands plus fine diffraction lines.
    float bandWave = sin(sweep * 19.0 + sin(uv.y * 5.0 + phase * 6.28318) * 1.4);
    float bands = pow(0.5 + 0.5 * bandWave, 2.0);
    float fineLines = 0.5 + 0.5 * sin(uv.x * 105.0 - uv.y * 63.0 + phase * 4.0);

    // A moving, diagonal white specular streak.
    float2 delta = uv - pointer;
    float2 axis = float2(delta.x * 0.78 + delta.y * 0.42,
                         -delta.x * 0.42 + delta.y * 0.78);
    float hotspot = exp(-dot(axis * float2(3.2, 1.55), axis * float2(3.2, 1.55)));
    float streak = exp(-abs(axis.y + sin(phase * 6.28318) * 0.12) * 22.0);
    float glint = clamp(hotspot * 0.42 + streak * 0.30, 0.0, 0.78);

    float strength = interacting > 0.5 ? 1.0 : 0.78;
    float foilAmount = (0.10 + bands * 0.43 + fineLines * 0.055) * strength;

    float3 base = float3(currentColor.rgb);
    float3 prismatic = mix(base, rainbow, clamp(foilAmount, 0.0, 0.62));
    float3 lit = prismatic + glint * float3(0.72, 0.86, 1.0);

    // A subtle luminous lift keeps dark details readable without washing them out.
    lit += bands * strength * float3(0.055, 0.075, 0.12);
    lit = clamp(lit, 0.0, 1.0);

    return half4(half3(lit), currentColor.a);
}
