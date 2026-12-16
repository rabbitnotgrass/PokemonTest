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
        let frameWidth = size.width * 0.82
        let frameHeight = size.height * 0.64

        return ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            .white.opacity(0.82),
                            .cyan.opacity(0.78),
                            .white.opacity(0.30),
                            .purple.opacity(0.72),
                            .white.opacity(0.78)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.8
                )
                .shadow(color: .cyan.opacity(0.22), radius: 7)
                .frame(width: frameWidth, height: frameHeight)

            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(.white.opacity(0.24), lineWidth: 0.65)
                .frame(width: frameWidth - 7, height: frameHeight - 7)

            // Small metallic details make it read as a physical picture frame.
            HStack(spacing: 0) {
                frameCorner
                Spacer()
                frameCorner
                    .rotationEffect(.degrees(90))
            }
            .frame(width: frameWidth - 12)
            .frame(height: frameHeight - 12)

            HStack {
                frameCorner
                    .rotationEffect(.degrees(-90))
                Spacer()
                frameCorner
                    .rotationEffect(.degrees(180))
            }
            .frame(width: frameWidth - 12)
            .frame(height: frameHeight - 12)

            RoundedRectangle(cornerRadius: 1)
                .fill(LinearGradient(colors: [.white.opacity(0.9), .cyan.opacity(0.8)], startPoint: .top, endPoint: .bottom))
                .frame(width: 7, height: 7)
                .rotationEffect(.degrees(45))
                .offset(y: -frameHeight / 2)

            RoundedRectangle(cornerRadius: 1)
                .fill(LinearGradient(colors: [.purple.opacity(0.8), .white.opacity(0.9)], startPoint: .top, endPoint: .bottom))
                .frame(width: 7, height: 7)
                .rotationEffect(.degrees(45))
                .offset(y: frameHeight / 2)
        }
        .frame(width: size.width, height: size.height)
    }

    private var frameCorner: some View {
        RoundedRectangle(cornerRadius: 1)
            .fill(.white.opacity(0.72))
            .frame(width: 9, height: 2)
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: 1)
                    .fill(.white.opacity(0.72))
                    .frame(width: 2, height: 9)
            }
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
