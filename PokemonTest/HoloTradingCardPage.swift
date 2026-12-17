import SwiftUI

struct HoloTradingCardPage: View {
    @State private var isFront = false
    @State private var dragPoint = CGSize.zero
    @State private var isDragging = false

    private let cardRatio: CGFloat = 0.70

    private var tiltX: Double { Double(-dragPoint.height / 8) }
    private var tiltY: Double { Double(dragPoint.width / 7) }

    var body: some View {
        GeometryReader { geo in
            let cardWidth = min(geo.size.width - 44, 390)
            let cardHeight = cardWidth / cardRatio

            ZStack {
                Color(red: 0.018, green: 0.025, blue: 0.055).ignoresSafeArea()
                RadialGradient(colors: [.cyan.opacity(0.17), .clear],
                               center: .init(x: 0.5, y: 0.38),
                               startRadius: 5, endRadius: 360)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    header
                        .padding(.top, 18)

                    Spacer(minLength: 18)

                    VStack(spacing: 18) {
                        card(width: cardWidth, height: cardHeight)
                            .frame(width: cardWidth, height: cardHeight)
                            .rotation3DEffect(.degrees(tiltX), axis: (x: 1, y: 0, z: 0), perspective: 0.62)
                            .rotation3DEffect(.degrees(tiltY), axis: (x: 0, y: 1, z: 0), perspective: 0.62)
                            .scaleEffect(isDragging ? 1.025 : 1)
                            .shadow(color: .cyan.opacity(0.18), radius: 34, x: -10, y: 18)
                            .shadow(color: .purple.opacity(0.2), radius: 34, x: 12, y: 22)
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { value in
                                        isDragging = true
                                        dragPoint = CGSize(
                                            width: max(-90, min(90, value.translation.width)),
                                            height: max(-90, min(90, value.translation.height))
                                        )
                                    }
                                    .onEnded { value in
                                        if abs(value.translation.width) < 8 && abs(value.translation.height) < 8 {
                                            withAnimation(.spring(response: 0.62, dampingFraction: 0.78)) {
                                                isFront.toggle()
                                            }
                                        }
                                        withAnimation(.spring(response: 0.5, dampingFraction: 0.72)) {
                                            dragPoint = .zero
                                            isDragging = false
                                        }
                                    }
                            )

                        HStack(spacing: 8) {
                            Image(systemName: "hand.tap")
                            Text(isFront ? "TAP TO REVEAL BACK" : "TAP TO REVEAL FRONT")
                            Circle().fill(.cyan).frame(width: 4, height: 4)
                            Text("DRAG TO ROTATE")
                        }
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .tracking(1.5)
                        .foregroundStyle(.white.opacity(0.48))
                    }

                    Spacer(minLength: 20)

                    layerLegend
                        .padding(.bottom, 28)
                }
                .padding(.horizontal, 22)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles.rectangle.stack")
                        .foregroundStyle(.cyan)
                    Text("POKÉMON / HOLO LAB")
                        .foregroundStyle(.white)
                }
                .font(.system(size: 11, weight: .black, design: .rounded))
                .tracking(2)
                Text("LENTICULAR  ·  2.5D CARD")
                    .font(.system(size: 8, weight: .bold))
                    .tracking(2.2)
                    .foregroundStyle(.white.opacity(0.35))
            }
            Spacer()
            Text(isFront ? "FRONT SIDE" : "BACK SIDE")
                .font(.system(size: 8, weight: .black))
                .tracking(1.4)
                .foregroundStyle(isFront ? .cyan : .white.opacity(0.55))
                .padding(.horizontal, 11)
                .padding(.vertical, 8)
                .background(.white.opacity(0.06), in: Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.12), lineWidth: 1))
        }
    }

    private func card(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            if isFront {
                frontFace(width: width, height: height)
                    .rotation3DEffect(.degrees(0), axis: (x: 0, y: 1, z: 0))
                    .transition(.opacity)
            } else {
                backFace(width: width, height: height)
                    .transition(.opacity)
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 25, style: .continuous)
                .strokeBorder(
                    LinearGradient(colors: [.white.opacity(0.95), .cyan.opacity(0.7), .purple.opacity(0.75), .white.opacity(0.4)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 1.4
                )
        }
        .rotation3DEffect(.degrees(isFront ? 0 : 0), axis: (x: 0, y: 1, z: 0))
        .overlay(alignment: .top) {
            // Fine lenticular scan lines: a subtle optical texture, not a translucent pane.
            LenticularLines()
                .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
                .allowsHitTesting(false)
                .opacity(isFront ? 0.22 : 0.08)
        }
        .animation(.easeInOut(duration: 0.18), value: isFront)
    }

    // Layer 1: card back / reverse printing.
    private func backFace(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.035, green: 0.075, blue: 0.16),
                                    Color(red: 0.12, green: 0.055, blue: 0.22),
                                    Color(red: 0.025, green: 0.045, blue: 0.11)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle()
                .stroke(.cyan.opacity(0.32), lineWidth: 1)
                .frame(width: width * 0.76)
            Circle()
                .stroke(.purple.opacity(0.38), lineWidth: 1)
                .frame(width: width * 0.58)
            Image(systemName: "sparkles")
                .font(.system(size: 64, weight: .ultraLight))
                .foregroundStyle(.cyan.opacity(0.16))
            VStack(spacing: 0) {
                HStack {
                    Text("POKÉMON")
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .tracking(3)
                    Spacer()
                    Text("TCG · 001")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .tracking(1.5)
                }
                .foregroundStyle(.white.opacity(0.82))
                Spacer()
                ZStack {
                    Circle().fill(.cyan.opacity(0.08)).frame(width: width * 0.52)
                    Image(systemName: "circle.hexagongrid.fill")
                        .font(.system(size: 86, weight: .ultraLight))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.cyan.opacity(0.8), .purple.opacity(0.75))
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 36, weight: .light))
                        .foregroundStyle(.white.opacity(0.88))
                }
                Spacer()
                VStack(spacing: 8) {
                    Rectangle().fill(.white.opacity(0.28)).frame(height: 0.7)
                    Text("ILLUSTRATED COLLECTION")
                        .font(.system(size: 9, weight: .black))
                        .tracking(2.5)
                    Text("TURN THE CARD TO DISCOVER")
                        .font(.system(size: 7, weight: .medium))
                        .tracking(2)
                        .foregroundStyle(.white.opacity(0.45))
                }
                .foregroundStyle(.white.opacity(0.72))
            }
            .padding(22)
        }
        .frame(width: width, height: height)
        .overlay {
            RoundedRectangle(cornerRadius: 25)
                .stroke(.white.opacity(0.12), lineWidth: 7)
                .padding(7)
        }
    }

    private func frontFace(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            // Layer 2: background plane, with the smallest parallax travel.
            Image("CardBackground")
                .resizable()
                .scaledToFill()
                .frame(width: width, height: height)
                .clipped()
                .offset(x: dragPoint.width * -0.055, y: dragPoint.height * -0.055)

            LinearGradient(colors: [.black.opacity(0.05), .clear, .black.opacity(0.42)],
                           startPoint: .top, endPoint: .bottom)

            // Layer 3: isolated subject plane, moving farther than the background.
            Image("CardSubject")
                .resizable()
                .scaledToFit()
                .frame(width: width * 0.98, height: height * 0.87)
                .offset(x: dragPoint.width * 0.12, y: dragPoint.height * 0.10 + height * 0.015)
                .shadow(color: .cyan.opacity(0.32), radius: 15, x: 0, y: 4)

            // Layer 4: typography plane, independent from the subject cutout.
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("CELESTIAL SERIES")
                            .font(.system(size: 7, weight: .black))
                            .tracking(2.1)
                            .foregroundStyle(.white.opacity(0.72))
                        Text("ARCANE SPARK")
                            .font(.system(size: 20, weight: .black, design: .rounded))
                            .tracking(0.2)
                            .foregroundStyle(.white)
                            .shadow(color: .cyan.opacity(0.6), radius: 8)
                    }
                    Spacer()
                    Text("EX")
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(LinearGradient(colors: [.cyan.opacity(0.8), .purple.opacity(0.8)],
                                                   startPoint: .topLeading, endPoint: .bottomTrailing), in: Capsule())
                }
                Spacer()
                HStack {
                    Label("PS 180", systemImage: "heart.fill")
                    Spacer()
                    Text("NO. 001")
                }
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.92))
                Spacer()
                Rectangle()
                    .fill(.white.opacity(0.5))
                    .frame(height: 0.7)
                HStack {
                    Label("CRYSTAL SURGE", systemImage: "bolt.fill")
                    Spacer()
                    Text("120")
                }
                .font(.system(size: 10, weight: .black))
                .foregroundStyle(.white)
                .padding(.top, 9)
                Text("Ancient energy awakens within the luminous crystal core.")
                    .font(.system(size: 8, weight: .medium))
                    .foregroundStyle(.white.opacity(0.75))
                    .padding(.top, 5)
                HStack {
                    Text("ILLUSTRATION RARE")
                    Spacer()
                    Text("HOLO LAB · ORIGINAL")
                }
                .font(.system(size: 6, weight: .bold))
                .tracking(1)
                .foregroundStyle(.white.opacity(0.58))
                .padding(.top, 10)
            }
            .padding(19)
            .offset(x: dragPoint.width * 0.025, y: dragPoint.height * 0.025)

            // Layer 5: transparent frame PNG sits over the subject, not in front as a glass pane.
            Image("CardFrame")
                .resizable()
                .scaledToFill()
                .frame(width: width, height: height)
                .clipped()
                .offset(x: dragPoint.width * 0.035, y: dragPoint.height * 0.035)
                .allowsHitTesting(false)

            // Holographic diffraction is a restrained color/brightness treatment on the card surface.
            HoloDiffraction(pointer: dragPoint)
                .blendMode(.screen)
                .opacity(0.42)
                .allowsHitTesting(false)
        }
        .frame(width: width, height: height)
    }

    private var layerLegend: some View {
        VStack(spacing: 13) {
            HStack {
                Text("FIVE-LAYER CONSTRUCTION")
                    .font(.system(size: 9, weight: .black))
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.5))
                Spacer()
                Text("2.5D PARALLAX")
                    .font(.system(size: 8, weight: .bold))
                    .tracking(1.3)
                    .foregroundStyle(.cyan.opacity(0.75))
            }
            HStack(spacing: 0) {
                layerItem("01", "BACK")
                layerItem("02", "BG")
                layerItem("03", "SUBJECT")
                layerItem("04", "TYPE")
                layerItem("05", "FRAME")
            }
        }
        .padding(15)
        .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.08), lineWidth: 1))
    }

    private func layerItem(_ number: String, _ name: String) -> some View {
        VStack(spacing: 6) {
            Text(number)
                .font(.system(size: 9, weight: .black, design: .monospaced))
                .foregroundStyle(.cyan.opacity(0.85))
            Text(name)
                .font(.system(size: 7, weight: .bold))
                .tracking(0.6)
                .foregroundStyle(.white.opacity(0.48))
        }
        .frame(maxWidth: .infinity)
    }
}

private struct LenticularLines: View {
    var body: some View {
        Canvas { context, size in
            var path = Path()
            stride(from: 0.0, through: size.height, by: 4).forEach { y in
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
            }
            context.stroke(path, with: .color(.white.opacity(0.16)), lineWidth: 0.45)
        }
    }
}

private struct HoloDiffraction: View {
    let pointer: CGSize

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(
                    stops: [
                        .init(color: .cyan.opacity(0.0), location: 0.05),
                        .init(color: .cyan.opacity(0.24), location: 0.32),
                        .init(color: .purple.opacity(0.28), location: 0.52),
                        .init(color: .pink.opacity(0.18), location: 0.68),
                        .init(color: .clear, location: 0.95)
                    ],
                    startPoint: UnitPoint(x: 0.1 + pointer.width / 260, y: 0),
                    endPoint: UnitPoint(x: 0.9 + pointer.width / 260, y: 1)
                )
                LenticularLines()
                    .opacity(0.38)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}

#Preview {
    HoloTradingCardPage()
}
