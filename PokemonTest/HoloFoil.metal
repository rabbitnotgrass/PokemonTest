#include <metal_stdlib>
#include <SwiftUI/SwiftUI.h>
using namespace metal;

// Measures local luminance changes while ignoring transparent silhouette edges.
// Strong internal contrast boundaries (illustration linework) become neon lines.
float neonLineEdge(SwiftUI::Layer layer, float2 p) {
    constexpr float d = 1.25;

    half4 center = layer.sample(p);
    if (center.a < 0.82h) {
        return 0.0;
    }

    half4 leftColor  = layer.sample(p + float2(-d, 0.0));
    half4 rightColor = layer.sample(p + float2( d, 0.0));
    half4 upColor    = layer.sample(p + float2(0.0, -d));
    half4 downColor  = layer.sample(p + float2(0.0,  d));

    // Ignore samples crossing the transparent outside of the character.
    if (leftColor.a < 0.82h || rightColor.a < 0.82h ||
        upColor.a < 0.82h || downColor.a < 0.82h) {
        return 0.0;
    }

    float3 cL = float3(leftColor.rgb) / max(float(leftColor.a), 0.001);
    float3 cR = float3(rightColor.rgb) / max(float(rightColor.a), 0.001);
    float3 cU = float3(upColor.rgb) / max(float(upColor.a), 0.001);
    float3 cD = float3(downColor.rgb) / max(float(downColor.a), 0.001);

    float lL = dot(cL, float3(0.2126, 0.7152, 0.0722));
    float lR = dot(cR, float3(0.2126, 0.7152, 0.0722));
    float lU = dot(cU, float3(0.2126, 0.7152, 0.0722));
    float lD = dot(cD, float3(0.2126, 0.7152, 0.0722));

    float gradient = length(float2(lR - lL, lD - lU));
    return smoothstep(0.10, 0.30, gradient);
}

[[ stitchable ]] half4 neonLineGlow(
    float2 position,
    SwiftUI::Layer layer
) {
    half4 source = layer.sample(position);
    float alpha = float(source.a);

    // Preserve fully/mostly transparent pixels exactly.
    if (alpha < 0.02) {
        return source;
    }

    float centerEdge = neonLineEdge(layer, position);

    // Nearby contour detections create a soft halo around internal linework.
    float nearEdge = max(
        neonLineEdge(layer, position + float2( 2.5, 0.0)),
        neonLineEdge(layer, position + float2(-2.5, 0.0))
    );
    nearEdge = max(nearEdge, max(
        neonLineEdge(layer, position + float2(0.0,  2.5)),
        neonLineEdge(layer, position + float2(0.0, -2.5))
    ));

    float farEdge = max(
        neonLineEdge(layer, position + float2( 4.5, 0.0)),
        neonLineEdge(layer, position + float2(-4.5, 0.0))
    );
    farEdge = max(farEdge, max(
        neonLineEdge(layer, position + float2(0.0,  4.5)),
        neonLineEdge(layer, position + float2(0.0, -4.5))
    ));

    float glow = clamp(centerEdge * 0.72 + nearEdge * 0.38 + farEdge * 0.16, 0.0, 1.0);

    // Cyan-to-violet neon tint, varying gently across the illustration.
    float hueMix = smoothstep(0.05, 0.95, position.x * 0.65 + position.y * 0.35);
    float3 neon = mix(float3(0.05, 0.88, 1.0), float3(0.68, 0.20, 1.0), hueMix);

    float3 rgb = float3(source.rgb);
    rgb += neon * glow * alpha * 0.82;
    rgb += float3(0.22, 0.48, 0.62) * centerEdge * alpha * 0.22;

    // Keep valid premultiplied output and the original image alpha.
    rgb = clamp(rgb, 0.0, alpha);
    return half4(half3(rgb), source.a);
}
