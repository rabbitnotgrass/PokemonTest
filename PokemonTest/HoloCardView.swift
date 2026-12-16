import SwiftUI

/// Interactive 2.5D trading card prototype.
/// Supply separate background and subject artwork to increase the parallax depth.
struct HoloCardView: View {
    @State private var pointer = CGPoint(x: 0.5, y: 0.5)
    @State private var isInteracting = false
    @State private var shimmerPhase: Float = 0

    private var tiltX: Double {
        isInteracting ? Double((pointer.y - 0.5) * -24) : 0
    }

    private var tiltY: Double {
        isInteracting ? Double((pointer.x - 0.5) * 28) : 0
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

                holoOverlay(size: size)
                    .allowsHitTesting(false)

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
            .shadow(color: .cyan.opacity(isInteracting ? 0.28 : 0.13), radius: 25, x: -8, y: 4)
            .shadow(color: .purple.opacity(0.22), radius: 30, x: 12, y: 18)
            .shadow(color: .black.opacity(0.55), radius: 28, x: 0, y: 22)
            .rotation3DEffect(.degrees(tiltX), axis: (x: 1, y: 0, z: 0), perspective: 0.52)
            .rotation3DEffect(.degrees(tiltY), axis: (x: 0, y: 1, z: 0), perspective: 0.52)
            .scaleEffect(isInteracting ? 1.025 : 1)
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
                withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                    shimmerPhase = 1
                }
            }
        }
        .accessibilityLabel("Interactive holographic trading card. Drag to tilt.")
    }

    private var cardBase: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.10, green: 0.15, blue: 0.30),
                    Color(red: 0.13, green: 0.08, blue: 0.26),
                    Color(red: 0.035, green: 0.09, blue: 0.17)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [.cyan.opacity(0.32), .clear],
                center: UnitPoint(x: 0.48, y: 0.43),
                startRadius: 2,
                endRadius: 230
            )

            RadialGradient(
                colors: [.pink.opacity(0.25), .clear],
                center: UnitPoint(x: 0.88, y: 0.72),
                startRadius: 1,
                endRadius: 190
            )
        }
    }

    private func backgroundArtwork(in size: CGSize) -> some View {
        ZStack {
            // Distant nebula and star field move more slowly than the foreground.
            Circle()
                .fill(
                    RadialGradient(colors: [.blue.opacity(0.55), .purple.opacity(0.15), .clear], center: .center, startRadius: 2, endRadius: 145)
                )
                .frame(width: size.width * 0.9, height: size.width * 0.9)
                .offset(x: -size.width * 0.12, y: -size.height * 0.08)

            ForEach(0..<34, id: \.self) { index in
                Circle()
                    .fill(.white.opacity(index.isMultiple(of: 4) ? 0.9 : 0.42))
                    .frame(width: index.isMultiple(of: 5) ? 2.5 : 1.2)
                    .position(
                        x: CGFloat((index * 47 + 19) % 307) / 307 * size.width,
                        y: CGFloat((index * 71 + 31) % 467) / 467 * size.height
                    )
            }

            Ellipse()
                .stroke(.cyan.opacity(0.28), lineWidth: 1)
                .frame(width: size.width * 0.82, height: size.height * 0.32)
                .rotationEffect(.degrees(-28))
                .offset(y: size.height * 0.02)
        }
        .offset(
            x: isInteracting ? (0.5 - pointer.x) * 13 : 0,
            y: isInteracting ? (0.5 - pointer.y) * 10 : 0
        )
    }

    private func decorativeRings(in size: CGSize) -> some View {
        ZStack {
            Circle()
                .stroke(
                    AngularGradient(colors: [.cyan.opacity(0.05), .cyan.opacity(0.7), .purple.opacity(0.5), .pink.opacity(0.1), .cyan.opacity(0.05)], center: .center),
                    lineWidth: 2
                )
                .frame(width: size.width * 0.78)
                .offset(x: size.width * 0.08, y: size.height * 0.03)

            Circle()
                .stroke(.white.opacity(0.13), style: StrokeStyle(lineWidth: 1, dash: [3, 7]))
                .frame(width: size.width * 0.9)
                .offset(x: size.width * 0.08, y: size.height * 0.03)
        }
        .offset(
            x: isInteracting ? (0.5 - pointer.x) * 22 : 0,
            y: isInteracting ? (0.5 - pointer.y) * 17 : 0
        )
    }

    private func foregroundCreature(in size: CGSize) -> some View {
        ZStack {
            // Original placeholder creature artwork. Replace with a transparent PNG
            // or layered character render for a real card-specific parallax cutout.
            Circle()
                .fill(
                    RadialGradient(
                        colors: [.white.opacity(0.95), .cyan.opacity(0.8), .purple.opacity(0.18), .clear],
                        center: .center,
                        startRadius: 3,
                        endRadius: size.width * 0.31
                    )
                )
                .frame(width: size.width * 0.72, height: size.width * 0.72)
                .blur(radius: 3)

            Image(systemName: "pawprint.fill")
                .font(.system(size: size.width * 0.39, weight: .regular))
                .symbolRenderingMode(.palette)
                .foregroundStyle(.white, .cyan.opacity(0.8))
                .shadow(color: .cyan.opacity(0.9), radius: 18)
                .shadow(color: .purple.opacity(0.7), radius: 28, x: 8, y: 10)

            Image(systemName: "sparkle")
                .font(.system(size: 31, weight: .light))
                .foregroundStyle(.white)
                .offset(x: size.width * 0.25, y: -size.height * 0.12)

            Image(systemName: "sparkle")
                .font(.system(size: 17, weight: .light))
                .foregroundStyle(.cyan)
                .offset(x: -size.width * 0.25, y: size.height * 0.08)
        }
        .offset(
            x: isInteracting ? (pointer.x - 0.5) * 34 : 0,
            y: isInteracting ? (pointer.y - 0.5) * 28 : 0
        )
        .scaleEffect(isInteracting ? 1.035 : 1)
        .shadow(color: .black.opacity(0.22), radius: 12, x: 0, y: 13)
    }

    private var cardText: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("CELESTIAL SERIES")
                        .font(.system(size: 8, weight: .black))
                        .tracking(2)
                        .foregroundStyle(.white.opacity(0.58))
                    Text("ASTRAL FOX")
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
                    .background(LinearGradient(colors: [.cyan.opacity(0.7), .purple.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing), in: Capsule())
                    .overlay(Capsule().stroke(.white.opacity(0.7), lineWidth: 0.7))
            }

            Spacer()

            HStack {
                Label("PS 180", systemImage: "heart.fill")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white.opacity(0.82))
                Spacer()
                Text("NO. 001")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(.white.opacity(0.48))
            }

            Spacer()

            VStack(alignment: .leading, spacing: 7) {
                Rectangle()
                    .fill(LinearGradient(colors: [.clear, .white.opacity(0.65), .clear], startPoint: .leading, endPoint: .trailing))
                    .frame(height: 0.7)

                HStack(spacing: 7) {
                    Image(systemName: "moon.stars.fill")
                    Text("LUNAR FLASH")
                        .tracking(1.4)
                    Spacer()
                    Text("120")
                        .fontWeight(.black)
                }
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white.opacity(0.9))

                Text("A mysterious light gathers around this rare celestial creature.")
                    .font(.system(size: 8, weight: .medium))
                    .foregroundStyle(.white.opacity(0.58))
                    .lineLimit(2)

                HStack {
                    Text("ILLUSTRATION RARE")
                    Spacer()
                    Text("© HOLO LAB · DEMO ART")
                }
                .font(.system(size: 6, weight: .bold))
                .tracking(1)
                .foregroundStyle(.white.opacity(0.36))
                .padding(.top, 5)
            }
        }
        .padding(19)
        .allowsHitTesting(false)
    }

    private func holoOverlay(size: CGSize) -> some View {
        Rectangle()
            .fill(.white.opacity(0.001))
            .colorEffect(
                ShaderLibrary.default.holoFoil(
                    .float(Float(size.width)),
                    .float(Float(size.height)),
                    .float(Float(pointer.x)),
                    .float(Float(pointer.y)),
                    .float(shimmerPhase),
                    .float(isInteracting ? 1 : 0)
                )
            )
            .blendMode(.screen)
            .opacity(isInteracting ? 0.95 : 0.62)
    }

    private var edgeGlint: some View {
        RoundedRectangle(cornerRadius: 25, style: .continuous)
            .stroke(
                LinearGradient(
                    colors: [.white.opacity(0.75), .cyan.opacity(0.05), .purple.opacity(0.35), .white.opacity(0.12)],
                    startPoint: UnitPoint(x: pointer.x, y: pointer.y),
                    endPoint: UnitPoint(x: 1 - pointer.x, y: 1 - pointer.y)
                ),
                lineWidth: isInteracting ? 2 : 1
            )
            .shadow(color: .cyan.opacity(isInteracting ? 0.55 : 0.15), radius: isInteracting ? 12 : 4)
    }
}
