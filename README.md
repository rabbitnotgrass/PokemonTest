# PokémonTest — Holo Lab

A native SwiftUI + Metal prototype for an interactive 2.5D holographic trading card.

## Features

- Touch-driven 3D tilt with perspective and spring return.
- Independent background and foreground parallax layers.
- Metal-based prismatic foil shader that responds to pointer position.
- Animated shimmer, star field, reflective edge and layered glow.
- Reusable `HoloCardView` component.

## Run

1. Open `PokemonTest.xcodeproj` in Xcode.
2. Select the `PokemonTest` scheme and an iOS Simulator (or connected iPhone).
3. Build and run.

The project currently targets iOS 26.2, matching the existing project configuration.

## Replace the demo artwork

The current card uses original SwiftUI placeholder artwork so the project runs without external image assets.

For a more convincing card-specific 2.5D result, prepare:

- `card-background.png`: the card art with the foreground character removed and the background filled in.
- `card-subject.png`: transparent PNG containing only the character.
- Optional depth map / additional foreground FX layers.

Add the images to `PokemonTest/Assets.xcassets` and replace the placeholder content in `HoloCardView.foregroundCreature(in:)` and `backgroundArtwork(in:)` with image layers. Keep the foreground layer moving farther than the background layer to exaggerate parallax.

## Rendering notes

The Metal function `holoFoil` is called through SwiftUI's `ShaderLibrary`. The shader combines a view-dependent rainbow spectrum, fine interference bands and a specular highlight. The 3D transform and parallax are handled by SwiftUI.

This is a visual prototype, not a Pokémon game or an official Pokémon product. The demo artwork is original placeholder artwork.
