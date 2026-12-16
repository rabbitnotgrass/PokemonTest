# PokémonTest — Holo Lab

A native SwiftUI + Metal prototype for an interactive 2.5D holographic trading card.

## Features

- Touch-driven 3D tilt with perspective and spring return.
- Separate background and transparent foreground artwork with independent parallax.
- Metal-based prismatic foil shader that responds to pointer position.
- Animated shimmer, reflective edge and layered glow.
- Reusable `HoloCardView` component.

## Run

1. Open `PokemonTest.xcodeproj` in Xcode.
2. Select the `PokemonTest` scheme and an iOS Simulator (or connected iPhone).
3. Build and run.

The project currently targets iOS 26.2, matching the existing project configuration.

## Artwork assets

The card now loads the generated artwork from `PokemonTest/Assets.xcassets`:

- `CardBackground`: full-bleed background artwork. It moves slightly during drag to create the distant layer.
- `CardSubject`: foreground creature artwork. It moves farther than the background to create the main parallax separation.
- `CardDepth`: optional grayscale depth-map asset reserved for a future depth-aware shader pass. It is not currently sampled by the renderer.

To replace the artwork, keep the asset catalog names `CardBackground` and `CardSubject`, or update the corresponding `Image(...)` names in `HoloCardView.swift`. The subject image should have a transparent alpha channel for clean compositing.

## Rendering notes

The Metal function `holoFoil` is called through SwiftUI's `ShaderLibrary`. The shader combines a view-dependent rainbow spectrum, fine interference bands and a specular highlight. The 3D transform and image-layer parallax are handled by SwiftUI.

This is an original-art visual prototype and is not affiliated with any existing trading-card franchise.
