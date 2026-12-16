import SwiftUI

/// Interactive 2.5D trading card using artwork from the asset catalog.
struct HoloCardView: View {
    @State private var pointer = CGPoint(x: 0.5, y: 0.5)
    @State private var isInteracting = false

    /// Overall contour-light strength. 0.65x keeps the glow visible but restrained.
    private let contourGlowIntensity: Double = 0.65
    /// Subtle prismatic color on the character only; independent from contour glow.
    private let rainbowFoilIntensity: Float = 0.35

    private var activePointer: CGPoint {
        isInteracting ? pointer : CGPoint(x: 0.5, y: 0.5)
    }

    private var visualIsActive: Bool {
        isInteracting
    }

    private var tiltX: Double {
        isInteracting ? Double((pointer.y - 0.5) * -64) : 0
    }

    private var tiltY: Double {
        isInteracting ? Double((pointer.x - 0.5) * 76) : 0
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size

            ZStack {
                cardBase
                backgroundArtwork(in: size)
                decorativeRings(in: size)
                foregroundCreature(in: size)

                // The frame is anchored to the card/background coordinate space.
                // It does not inherit the character's parallax offset.
                subjectFrame(in: size)
                    .zIndex(2)
                    .allowsHitTesting(false)

                cardText

                edgeGlint
                    .allowsHitTesting(false)
            }
            // A restrained contour pass follows the tilt direction and catches
            // the card artwork's structural/highlight edges, not just the subject.
            .layerEffect(
                ShaderLibrary.default.contourGlow(
                    .float2(Float(activePointer.x), Float(activePointer.y)),
                    .float2(Float(size.width), Float(size.height)),
                    .float(0.65)
                ),
                maxSampleOffset: CGSize(width: 1.5, height: 1.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 25, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.9), .cyan.opacity(0.45), .purple.opacity(0.55), .white.opacity(0.24)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.15
                    )
            }
            .shadow(color: .cyan.opacity(visualIsActive ? 0.28 : 0.13), radius: 25, x: -8, y: 4)
            .shadow(color: .purple.opacity(0.22), radius: 30, x: 12, y: 18)
            .shadow(color: .black.opacity(0.55), radius: 28, x: 0, y: 22)
            .rotation3DEffect(.degrees(tiltX), axis: (x: 1, y: 0, z: 0), perspective: 0.52)
            .rotation3DEffect(.degrees(tiltY), axis: (x: 0, y: 1, z: 0), perspective: 0.52)
            .scaleEffect(visualIsActive ? 1.025 : 1)
            .animation(.interactiveSpring(response: 0.24, dampingFraction: 0.72), value: pointer)
            .animation(.spring(response: 0.48, dampingFraction: 0.72), value: isInteracting)
            .contentShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        isInteracting = true
                        pointer = CGPoint(
                            x: min(max(value.location.x / max(size.width, 1), 0), 1),
                            y: min(max(value.location.y / max(size.height, 1), 0), 1)
                        )
                    }
                    .onEnded { _ in
                        withAnimation(.spring(response: 0.65, dampingFraction: 0.68)) {
                            isInteracting = false
                            pointer = CGPoint(x: 0.5, y: 0.5)
                        }
                    }
            )
        }
        .accessibilityLabel("Interactive holographic trading card. Drag to tilt.")
    }

    private var cardBase: some View {
        LinearGradient(
            colors: [
                Color(red: 0.10, green: 0.15, blue: 0.30),
                Color(red: 0.13, green: 0.08, blue: 0.26),
                Color(red: 0.035, green: 0.09, blue: 0.17)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private func backgroundArtwork(in size: CGSize) -> some View {
        Image("CardBackground")
            .resizable()
            .scaledToFill()
            .frame(width: size.width, height: size.height)
            .clipped()
            .scaleEffect(1.045)
            .offset(
                x: visualIsActive ? (0.5 - activePointer.x) * 30 : 0,
                y: visualIsActive ? (0.5 - activePointer.y) * 24 : 0
            )
    }

    private func decorativeRings(in size: CGSize) -> some View {
        ZStack {
            Circle()
                .stroke(
                    AngularGradient(
                        colors: [.cyan.opacity(0.05), .cyan.opacity(0.7), .purple.opacity(0.5), .pink.opacity(0.1), .cyan.opacity(0.05)],
                        center: .center
                    ),
                    lineWidth: 2
                )
                .frame(width: size.width * 0.78)
                .offset(x: size.width * 0.08, y: size.height * 0.03)

            Circle()
                .stroke(.white.opacity(0.13), style: StrokeStyle(lineWidth: 1, dash: [3, 7]))
                .frame(width: size.width * 0.9)
                .offset(x: size.width * 0.08, y: size.height * 0.03)
        }
        .blendMode(.screen)
        .offset(
            x: visualIsActive ? (0.5 - activePointer.x) * 28 : 0,
            y: visualIsActive ? (0.5 - activePointer.y) * 22 : 0
        )
    }

    private func foregroundCreature(in size: CGSize) -> some View {
        ZStack {
            Image("CardSubject")
                .resizable()
                .scaledToFit()
                .frame(width: size.width * 0.98, height: size.height * 0.88)
                // Restrained rainbow foil: preserves the artwork and follows card tilt.
                .colorEffect(
                    ShaderLibrary.default.rainbowFoil(
                        .float2(Float(size.width * 0.98), Float(size.height * 0.88)),
                        .float2(Float(activePointer.x), Float(activePointer.y)),
                        .float(rainbowFoilIntensity)
                    )
                )
                // Keep only a soft silhouette halo on the character;
                // the animated contour sweep is applied to the complete card below.
                .shadow(color: .cyan.opacity(visualIsActive ? 0.62 : 0.42), radius: visualIsActive ? 20 : 15, x: 0, y: 2)
                .shadow(color: .purple.opacity(visualIsActive ? 0.48 : 0.30), radius: visualIsActive ? 25 : 19, x: 5, y: 8)
                .shadow(color: .pink.opacity(visualIsActive ? 0.30 : 0.18), radius: 10, x: -3, y: -2)

        }
        .offset(
            x: visualIsActive ? (activePointer.x - 0.5) * 54 : 0,
            y: (size.height * 0.015) + (visualIsActive ? (activePointer.y - 0.5) * 44 : 0)
        )
        .scaleEffect(visualIsActive ? 1.045 : 1)
    }

    /// Transparent PNG frame aligned to the full card, composited above the character.
    private func subjectFrame(in size: CGSize) -> some View {
        Image("CardFrame")
            .resizable()
            .scaledToFill()
            .frame(width: size.width, height: size.height)
            .clipped()
            // The transparent PNG preserves its original colors while its alpha
            // silhouette receives a soft cyan/violet contour emission.
            .shadow(color: .cyan.opacity(0.34 * contourGlowIntensity), radius: 5, x: 0, y: 0)
            .shadow(color: .purple.opacity(0.24 * contourGlowIntensity), radius: 10, x: 1, y: 2)
            .allowsHitTesting(false)
    }

    private var cardText: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("CELESTIAL SERIES")
                        .font(.system(size: 8, weight: .black))
                        .tracking(2)
                        .foregroundStyle(.white.opacity(0.72))
                    Text("ARCANE SPARK")
                        .font(.system(size: 19, weight: .black, design: .rounded))
                        .tracking(0.4)
                        .foregroundStyle(.white)
                        .shadow(color: .cyan.opacity(0.6), radius: 9)
                }
                Spacer()
                Text("EX")
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        LinearGradient(colors: [.cyan.opacity(0.7), .purple.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: Capsule()
                    )
                    .overlay(Capsule().stroke(.white.opacity(0.7), lineWidth: 0.7))
            }

            Spacer()

            HStack {
                Label("PS 180", systemImage: "heart.fill")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white.opacity(0.9))
                Spacer()
                Text("NO. 001")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(.white.opacity(0.72))
            }

            Spacer()

            VStack(alignment: .leading, spacing: 7) {
                Rectangle()
                    .fill(LinearGradient(colors: [.clear, .white.opacity(0.75), .clear], startPoint: .leading, endPoint: .trailing))
                    .frame(height: 0.7)

                HStack(spacing: 7) {
                    Image(systemName: "bolt.fill")
                    Text("CRYSTAL SURGE")
                        .tracking(1.4)
                    Spacer()
                    Text("120")
                        .fontWeight(.black)
                }
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white)

                Text("Ancient energy awakens within the luminous crystal core.")
                    .font(.system(size: 8, weight: .medium))
                    .foregroundStyle(.white.opacity(0.78))
                    .lineLimit(2)

                HStack {
                    Text("ILLUSTRATION RARE")
                    Spacer()
                    Text("HOLO LAB · ORIGINAL")
                }
                .font(.system(size: 6, weight: .bold))
                .tracking(1)
                .foregroundStyle(.white.opacity(0.62))
                .padding(.top, 5)
            }
        }
        .padding(19)
        .allowsHitTesting(false)
    }

    /// Card-wide contour glow and a directional highlight sweep that follows tilt.
    private var edgeGlint: some View {
        let intensity = contourGlowIntensity
        let sweepX = activePointer.x
        let sweepY = activePointer.y
        let sweepStart = UnitPoint(x: sweepX, y: sweepY)
        let sweepEnd = UnitPoint(x: 1 - sweepX, y: 1 - sweepY)

        return ZStack {
            // Broad, soft colored emission around the card silhouette.
            RoundedRectangle(cornerRadius: 25, style: .continuous)
                .stroke(
                    AngularGradient(
                        colors: [
                            .cyan.opacity(0.12 * intensity),
                            .blue.opacity(0.52 * intensity),
                            .purple.opacity(0.62 * intensity),
                            .pink.opacity(0.28 * intensity),
                            .white.opacity(0.72 * intensity),
                            .cyan.opacity(0.12 * intensity)
                        ],
                        center: .center,
                        startAngle: .degrees(Double(activePointer.x - 0.5) * 100),
                        endAngle: .degrees(360 + Double(activePointer.y - 0.5) * 100)
                    ),
                    lineWidth: visualIsActive ? 2.2 : 1.35
                )
                .blur(radius: visualIsActive ? 8 : 5)
                .opacity(0.9)

            // Crisp metallic edge with a brighter highlight that travels as the card tilts.
            RoundedRectangle(cornerRadius: 25, style: .continuous)
                .stroke(
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0),
                            .init(color: .cyan.opacity(0.18 * intensity), location: 0.28),
                            .init(color: .white.opacity(0.82 * intensity), location: 0.48),
                            .init(color: .purple.opacity(0.58 * intensity), location: 0.58),
                            .init(color: .clear, location: 1)
                        ],
                        startPoint: sweepStart,
                        endPoint: sweepEnd
                    ),
                    lineWidth: visualIsActive ? 2.0 : 1.15
                )
                .shadow(color: .cyan.opacity(0.22 * intensity), radius: visualIsActive ? 9 : 5)
                .shadow(color: .purple.opacity(0.18 * intensity), radius: visualIsActive ? 12 : 6)

            // A narrow moving sheen gives the border a foil-like glint, not a surface reflection.
            RoundedRectangle(cornerRadius: 25, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            .clear,
                            .white.opacity((visualIsActive ? 0.72 : 0.30) * intensity),
                            .cyan.opacity(0.42 * intensity),
                            .clear
                        ],
                        startPoint: UnitPoint(x: 1 - sweepY, y: sweepX),
                        endPoint: UnitPoint(x: sweepY, y: 1 - sweepX)
                    ),
                    lineWidth: visualIsActive ? 0.9 : 0.55
                )
                .blur(radius: 0.7)
        }
        .allowsHitTesting(false)
    }
}
