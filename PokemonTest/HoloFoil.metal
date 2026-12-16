#include <metal_stdlib>
#include <SwiftUI/SwiftUI.h>
using namespace metal;

// Detect visible luminance and color transitions in the composited card.
// Sampling only one pixel around the current point keeps the effect lightweight.
float contourEdge(SwiftUI::Layer layer, float2 p) {
    constexpr float d = 1.0;
    half4 c = layer.sample(p);
    half4 l = layer.sample(p + float2(-d, 0.0));
    half4 r = layer.sample(p + float2( d, 0.0));
    half4 u = layer.sample(p + float2(0.0, -d));
    half4 b = layer.sample(p + float2(0.0,  d));

    float3 lc = float3(l.rgb) / max(float(l.a), 0.001);
    float3 rc = float3(r.rgb) / max(float(r.a), 0.001);
    float3 uc = float3(u.rgb) / max(float(u.a), 0.001);
    float3 bc = float3(b.rgb) / max(float(b.a), 0.001);

    float lumX = dot(rc - lc, float3(0.2126, 0.7152, 0.0722));
    float lumY = dot(bc - uc, float3(0.2126, 0.7152, 0.0722));
    float colorX = length(rc - lc);
    float colorY = length(bc - uc);
    float edgeStrength = max(length(float2(lumX, lumY)), 0.42 * length(float2(colorX, colorY)));

    // Suppress tiny texture noise while retaining frame lines and clear artwork edges.
    return smoothstep(0.12, 0.34, edgeStrength);
}

[[ stitchable ]] half4 contourGlow(
    float2 position,
    SwiftUI::Layer layer,
    float2 pointer,
    float2 cardSize,
    float intensity
) {
    half4 source = layer.sample(position);
    float2 size = max(cardSize, float2(1.0));
    float2 uv = position / size;
    float2 aim = clamp(pointer, float2(0.0), float2(1.0));

    float edge = contourEdge(layer, position);

    // The sweep axis responds to the user's tilt position. The narrow bright
    // band travels across the card while a weaker contour glow remains visible.
    float2 direction = normalize((aim - 0.5) * float2(1.0, -1.0) + float2(0.001, 0.001));
    float projected = dot(uv - aim, direction);
    float sweep = exp(-abs(projected) * 19.0);
    float baseGlow = edge * 0.20;
    float movingGlow = edge * sweep * 0.78;
    float glow = clamp((baseGlow + movingGlow) * intensity, 0.0, 0.72);

    float hue = clamp(uv.x * 0.55 + uv.y * 0.45 + sweep * 0.12, 0.0, 1.0);
    float3 cyan = float3(0.20, 0.88, 1.0);
    float3 violet = float3(0.66, 0.34, 1.0);
    float3 tint = mix(cyan, violet, smoothstep(0.18, 0.92, hue));

    float3 rgb = float3(source.rgb);
    rgb += tint * glow * float(source.a);
    rgb = clamp(rgb, 0.0, float(source.a));
    return half4(half3(rgb), source.a);
}


// A clearly visible but still controlled prismatic foil pass for CardSubject.
// The low-level rainbow tint remains across the artwork; a broader moving band
// intensifies it as the user tilts the card. Transparent pixels stay untouched.
[[ stitchable ]] half4 rainbowFoil(
    float2 position,
    half4 source,
    float2 viewSize,
    float2 pointer,
    float intensity
) {
    float2 size = max(viewSize, float2(1.0));
    float2 uv = clamp(position / size, float2(0.0), float2(1.0));
    float2 aim = clamp(pointer, float2(0.0), float2(1.0));

    float2 tilt = aim - float2(0.5);
    float2 axis = normalize(float2(0.72, 0.52) + tilt * float2(1.15, -1.15));
    float projected = dot(uv, axis);
    float sweepPosition = dot(aim, axis);

    // Wider moving foil band, plus a subtle base iridescence over the subject.
    float distanceToSweep = abs(projected - sweepPosition);
    float band = 1.0 - smoothstep(0.06, 0.42, distanceToSweep);
    float texture = 0.82 + 0.18 * sin((uv.x * 2.1 + uv.y * 1.6) * 6.2831);
    float foil = clamp((0.13 + band * 0.72) * texture * intensity, 0.0, 0.78);

    // Spectral gradient shifts with the tilt and the artwork's position.
    float hue = fract(uv.x * 0.58 + uv.y * 0.42 + projected * 0.34 + aim.x * 0.18 - aim.y * 0.12);
    float3 rainbow = 0.5 + 0.5 * cos(
        6.2831853 * (hue + float3(0.00, 0.67, 0.33))
    );

    float alpha = float(source.a);
    if (alpha <= 0.001) {
        return source;
    }

    float3 base = float3(source.rgb) / alpha;
    // Stronger chroma blend makes the rainbow visible on the character,
    // while retaining enough original color to recognize the illustration.
    float blend = foil * 0.58;
    float3 tinted = mix(base, rainbow, blend);
    tinted += rainbow * foil * 0.12;
    tinted = clamp(tinted, 0.0, 1.0);

    return half4(half3(tinted * alpha), source.a);
}
