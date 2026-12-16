import SwiftUI

/// Interactive 2.5D trading card using artwork from the asset catalog.
struct HoloCardView: View {
    @State private var pointer = CGPoint(x: 0.5, y: 0.5)
    @State private var isInteracting = false
    @State private var shimmerPhase: Float = 0
    @StateObject private var motion = CardMotionManager()

    private var activePointer: CGPoint {
        isInteracting ? pointer : motion.pointer
    }

    private var visualIsActive: Bool {
        isInteracting || motion.isMoving
    }

    private var tiltX: Double {
        isInteracting ? Double((pointer.y - 0.5) * -64) : -motion.pitchDegrees
    }

    private var tiltY: Double {
        isInteracting ? Double((pointer.x - 0.5) * 76) : motion.rollDegrees
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size

            ZStack {
                cardBase
                backgroundArtwork(in: size)
                decorativeRings(in: size)
                foregroundCreature(in: size)

                cardText

                edgeGlint
                    .allowsHitTesting(false)
            }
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
            .onAppear {
                motion.start()
                withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                    shimmerPhase = 1
                }
            }
            .onDisappear {
                motion.stop()
            }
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
                .colorEffect(
                    ShaderLibrary.default.holoFoil(
                        .float(Float(size.width * 0.98)),
                        .float(Float(size.height * 0.88)),
                        .float(Float(activePointer.x)),
                        .float(Float(activePointer.y)),
                        .float(shimmerPhase),
                        .float(visualIsActive ? 1 : 0)
                    )
                )
                .shadow(color: .cyan.opacity(visualIsActive ? 0.34 : 0.20), radius: visualIsActive ? 16 : 12, x: 0, y: 4)
                .shadow(color: .purple.opacity(visualIsActive ? 0.24 : 0.12), radius: visualIsActive ? 20 : 14, x: 6, y: 9)
                .shadow(color: .white.opacity(visualIsActive ? 0.10 : 0.04), radius: 5, x: 0, y: -2)

            // A separate transparent-looking frame layer sits above the character.
            // It shares the character's movement, but receives no holographic shader.
            subjectFrame(in: size)
                .allowsHitTesting(false)
        }
        .offset(
            x: visualIsActive ? (activePointer.x - 0.5) * 54 : 0,
            y: (size.height * 0.015) + (visualIsActive ? (activePointer.y - 0.5) * 44 : 0)
        )
        .scaleEffect(visualIsActive ? 1.045 : 1)
    }

    private func subjectFrame(in size: CGSize) -> some View {
        let frameWidth = size.width * 0.90
        let frameHeight = size.height * 0.68
        let cornerInset: CGFloat = 13

        return ZStack {
            // Main polished metal rail.
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(
                    LinearGradient(
                        stops: [
                            .init(color: .white.opacity(0.88), location: 0),
                            .init(color: .cyan.opacity(0.82), location: 0.22),
                            .init(color: .white.opacity(0.34), location: 0.48),
                            .init(color: .purple.opacity(0.78), location: 0.76),
                            .init(color: .white.opacity(0.82), location: 1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2.2
                )
                .frame(width: frameWidth, height: frameHeight)
                .shadow(color: .cyan.opacity(0.24), radius: 8)

            // Dark inner bevel gives the frame a physical, machined edge.
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .stroke(.black.opacity(0.28), lineWidth: 1)
                .padding(4)
                .frame(width: frameWidth, height: frameHeight)

            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [.white.opacity(0.52), .cyan.opacity(0.18), .purple.opacity(0.38), .white.opacity(0.42)],
                        startPoint: .bottomLeading,
                        endPoint: .topTrailing
                    ),
                    lineWidth: 0.8
                )
                .padding(7)
                .frame(width: frameWidth, height: frameHeight)

            // Reinforced corner brackets.
            VStack {
                HStack {
                    frameCornerMark
                    Spacer()
                    frameCornerMark.rotationEffect(.degrees(90))
                }
                Spacer()
                HStack {
                    frameCornerMark.rotationEffect(.degrees(-90))
                    Spacer()
                    frameCornerMark.rotationEffect(.degrees(180))
                }
            }
            .padding(cornerInset)
            .frame(width: frameWidth, height: frameHeight)

            // Small fastening studs on the vertical rails.
            VStack {
                Spacer()
                HStack {
                    frameStud
                    Spacer()
                    frameStud
                }
                Spacer()
            }
            .frame(width: frameWidth - 5, height: frameHeight * 0.70)

            // Fine accent rails keep the center open and let the character remain visible.
            HStack(spacing: 0) {
                Capsule()
                    .fill(LinearGradient(colors: [.cyan.opacity(0.75), .white.opacity(0.18)], startPoint: .top, endPoint: .bottom))
                    .frame(width: 1, height: frameHeight * 0.34)
                Spacer()
                Capsule()
                    .fill(LinearGradient(colors: [.purple.opacity(0.65), .white.opacity(0.18)], startPoint: .top, endPoint: .bottom))
                    .frame(width: 1, height: frameHeight * 0.34)
            }
            .frame(width: frameWidth - 3)

            // Centered crystal details on the top and bottom rails.
            VStack {
                frameCrystal
                    .offset(y: -1)
                Spacer()
                frameCrystal
                    .offset(y: 1)
            }
            .frame(height: frameHeight + 1)
        }
        .frame(width: size.width, height: size.height)
        .allowsHitTesting(false)
    }

    private var frameCornerMark: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 1)
                .fill(.white.opacity(0.88))
                .frame(width: 17, height: 2)
            RoundedRectangle(cornerRadius: 1)
                .fill(.white.opacity(0.88))
                .frame(width: 2, height: 17)
            RoundedRectangle(cornerRadius: 1)
                .fill(.cyan.opacity(0.9))
                .frame(width: 7, height: 2)
                .offset(x: 3, y: 4)
        }
        .frame(width: 17, height: 17)
        .shadow(color: .cyan.opacity(0.28), radius: 3)
    }

    private var frameStud: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [.white.opacity(0.95), .cyan.opacity(0.72), .purple.opacity(0.38)],
                    center: .center,
                    startRadius: 0,
                    endRadius: 4
                )
            )
            .frame(width: 5, height: 5)
            .overlay(Circle().stroke(.white.opacity(0.72), lineWidth: 0.55))
            .shadow(color: .cyan.opacity(0.35), radius: 3)
    }

    private var frameCrystal: some View {
        RoundedRectangle(cornerRadius: 1)
            .fill(
                LinearGradient(
                    colors: [.white.opacity(0.95), .cyan.opacity(0.88), .purple.opacity(0.72)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 8, height: 8)
            .rotationEffect(.degrees(45))
            .overlay {
                RoundedRectangle(cornerRadius: 0.5)
                    .stroke(.white.opacity(0.8), lineWidth: 0.55)
                    .frame(width: 8, height: 8)
                    .rotationEffect(.degrees(45))
            }
            .shadow(color: .cyan.opacity(0.32), radius: 4)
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

    private var edgeGlint: some View {
        RoundedRectangle(cornerRadius: 25, style: .continuous)
            .stroke(
                LinearGradient(
                    colors: [.white.opacity(0.75), .cyan.opacity(0.05), .purple.opacity(0.35), .white.opacity(0.12)],
                    startPoint: UnitPoint(x: activePointer.x, y: activePointer.y),
                    endPoint: UnitPoint(x: 1 - activePointer.x, y: 1 - activePointer.y)
                ),
                lineWidth: visualIsActive ? 2.4 : 1.2
            )
            .shadow(color: .cyan.opacity(visualIsActive ? 0.28 : 0.08), radius: visualIsActive ? 10 : 4)
    }
}
