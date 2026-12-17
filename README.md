# PokémonTest — Holo Lab

Native iOS holographic card studio using SwiftUI and Metal.

## Features
- Touch-driven perspective tilt, spring return, tap-to-flip and continuous auto rotation.
- Eight procedural foil materials: Smooth, Hairline, Pillar beams, Crosshatch, Cracked ice, Glitter, Water ripple and Cat eye.
- Full face, Art window and Reverse holo foil masks.
- Live controls for foil intensity, texture scale and relief/specular response.
- Layered composition: background artwork, transparent subject, Metal foil, card typography and the original-color frame PNG on the topmost plane.
- PNG export through the native iOS share sheet.
- Animated 3-second H.264 MOV export rendered frame-by-frame with the current foil material and view-dependent light sweep.

## Run
Open the Xcode project, select the PokemonTest scheme and run on an iOS 26.2 simulator or device.

## Artwork
The asset catalog uses CardBackground, CardSubject and CardFrame. Keep the subject image transparent so its alpha channel can define the Art window and Reverse holo masks. The frame is composited last and is not recolored by the foil shader.

## Notes
Original-art prototype, not affiliated with any existing trading-card franchise. Video export uses MOV/H.264 on iOS rather than WebM.
