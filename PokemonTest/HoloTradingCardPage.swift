import SwiftUI

struct HoloTradingCardPage: View {
    @State private var isFront = false
    @State private var dragPoint = CGSize.zero
    @State private var isDragging = false
    @State private var depth: Double = 0
    @State private var contourGlow: Double = 0.15

    private let cardRatio: CGFloat = 0.70

    private var tiltX: Double { Double(-dragPoint.height / 8) }
    private var tiltY: Double { Double(dragPoint.width / 7) }

    var body: some View {
        GeometryReader { geo in
            let cardWidth = min(geo.size.width - 44, 370)
            let cardHeight = cardWidth / cardRatio

            ZStack {
                Color(red: 0.018, green: 0.025, blue: 0.055).ignoresSafeArea()
                RadialGradient(colors: [.cyan.opacity(0.17), .clear],
                               center: .init(x: 0.5, y: 0.38),
                               startRadius: 5, endRadius: 360)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    header.padding(.top, 14)
                    Spacer(minLength: 10)

                    VStack(spacing: 14) {
                        card(width: cardWidth, height: cardHeight)
                            .frame(width: cardWidth, height: cardHeight)
                            .rotation3DEffect(.degrees(tiltX), axis: (x: 1, y: 0, z: 0), perspective: 0.62)
                            .rotation3DEffect(.degrees(tiltY), axis: (x: 0, y: 1, z: 0), perspective: 0.62)
                            .scaleEffect(isDragging ? 1.018 : 1)
                            .shadow(color: .cyan.opacity(0.16), radius: 30, x: -8, y: 16)
                            .shadow(color: .purple.opacity(0.16), radius: 30, x: 8, y: 18)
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
                        .tracking(1.3)
                        .foregroundStyle(.white.opacity(0.45))
                    }

                    Spacer(minLength: 12)
                    layerLegend
                    controlPanel
                        .padding(.top, 10)
                        .padding(.bottom, 18)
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
                    Image(systemName: "sparkles.rectangle.stack").foregroundStyle(.cyan)
                    Text("POKÉMON / HOLO LAB").foregroundStyle(.white)
                }
                .font(.system(size: 11, weight: .black, design: .rounded))
                .tracking(2)
                Text("LENTICULAR  ·  REALTIME FOIL")
                    .font(.system(size: 8, weight: .bold))
                    .tracking(2.1)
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
            backFace(width: width, height: height)
                .rotation3DEffect(.degrees(isFront ? 180 : 0), axis: (x: 0, y: 1, z: 0), perspective: 0.55)
                .opacity(isFront ? 0 : 1)

            frontFace(width: width, height: height)
                .rotation3DEffect(.degrees(isFront ? 0 : -180), axis: (x: 0, y: 1, z: 0), perspective: 0.55)
                .opacity(isFront ? 1 : 0)
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 25, style: .continuous)
                .strokeBorder(.white.opacity(0.16), lineWidth: 0.8)
        }
        .animation(.spring(response: 0.72, dampingFraction: 0.82), value: isFront)
    }

    private func backFace(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.035, green: 0.075, blue: 0.16),
                                    Color(red: 0.12, green: 0.055, blue: 0.22),
                                    Color(red: 0.025, green: 0.045, blue: 0.11)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle().stroke(.cyan.opacity(0.32), lineWidth: 1).frame(width: width * 0.76)
            Circle().stroke(.purple.opacity(0.38), lineWidth: 1).frame(width: width * 0.58)
            Image(systemName: "sparkles")
                .font(.system(size: 64, weight: .ultraLight))
                .foregroundStyle(.cyan.opacity(0.16))
            VStack(spacing: 0) {
                HStack {
                    Text("POKÉMON").font(.system(size: 12, weight: .black, design: .rounded)).tracking(3)
                    Spacer()
                    Text("TCG · 001").font(.system(size: 8, weight: .bold, design: .monospaced)).tracking(1.5)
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
                    Text("ILLUSTRATED COLLECTION").font(.system(size: 9, weight: .black)).tracking(2.5)
                    Text("TURN THE CARD TO DISCOVER")
                        .font(.system(size: 7, weight: .medium)).tracking(2)
                        .foregroundStyle(.white.opacity(0.45))
                }
                .foregroundStyle(.white.opacity(0.72))
            }
            .padding(22)
        }
        .frame(width: width, height: height)
        .overlay {
            RoundedRectangle(cornerRadius: 25).stroke(.white.opacity(0.12), lineWidth: 7).padding(7)
        }
    }

    private func frontFace(width: CGFloat, height: CGFloat) -> some View {
        let viewX = dragPoint.width / 90
        let viewY = dragPoint.height / 90
        let signedDepth = CGFloat(depth)

        return ZStack {
            // Background plate: it moves independently, including at zero foreground depth.
            Image("CardBackground")
                .resizable()
                .scaledToFill()
                .frame(width: width, height: height)
                .clipped()
                .offset(x: -dragPoint.width * 0.045, y: -dragPoint.height * 0.045)

            LinearGradient(colors: [.black.opacity(0.04), .clear, .black.opacity(0.34)],
                           startPoint: .top, endPoint: .bottom)

            // Colored foreground: signed depth changes parallax direction, never layer order.
            Image("CardSubject")
                .resizable()
                .scaledToFit()
                .frame(width: width * 0.98, height: height * 0.87)
                .offset(
                    x: dragPoint.width * (0.055 + signedDepth * 0.018),
                    y: dragPoint.height * (0.05 + signedDepth * 0.018) + height * 0.015
                )
                .shadow(color: .cyan.opacity(contourGlow * 0.42), radius: 7 + contourGlow * 16, x: 0, y: 0)
                .shadow(color: .purple.opacity(contourGlow * 0.22), radius: 14 + contourGlow * 22, x: 0, y: 0)

            // Text and frame are the same upper UI plane, always above the character.
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("CELESTIAL SERIES")
                            .font(.system(size: 7, weight: .black)).tracking(2.1)
                            .foregroundStyle(.white.opacity(0.72))
                        Text("ARCANE SPARK")
                            .font(.system(size: 20, weight: .black, design: .rounded))
                            .tracking(0.2).foregroundStyle(.white)
                            .shadow(color: .cyan.opacity(0.42), radius: 6)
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
                Rectangle().fill(.white.opacity(0.5)).frame(height: 0.7)
                HStack {
                    Label("CRYSTAL SURGE", systemImage: "bolt.fill")
                    Spacer()
                    Text("120")
                }
                .font(.system(size: 10, weight: .black)).foregroundStyle(.white).padding(.top, 9)
                Text("Ancient energy awakens within the luminous crystal core.")
                    .font(.system(size: 8, weight: .medium))
                    .foregroundStyle(.white.opacity(0.75)).padding(.top, 5)
                HStack {
                    Text("ILLUSTRATION RARE")
                    Spacer()
                    Text("HOLO LAB · ORIGINAL")
                }
                .font(.system(size: 6, weight: .bold)).tracking(1)
                .foregroundStyle(.white.opacity(0.58)).padding(.top, 10)
            }
            .padding(19)
            .offset(x: dragPoint.width * max(0, signedDepth) * 0.018,
                    y: dragPoint.height * max(0, signedDepth) * 0.018)

            Image("CardFrame")
                .resizable()
                .scaledToFill()
                .frame(width: width, height: height)
                .clipped()
                .offset(x: dragPoint.width * max(0, signedDepth) * 0.018,
                        y: dragPoint.height * max(0, signedDepth) * 0.018)
                .allowsHitTesting(false)

            // Foil illumination is independent from the contour-glow control.
            HoloFoilSurface(viewX: viewX, viewY: viewY)
                .blendMode(.screen)
                .allowsHitTesting(false)
        }
        .frame(width: width, height: height)
    }

    private var layerLegend: some View {
        VStack(spacing: 11) {
            HStack {
                Text("LAYERED CARD RENDERING")
                    .font(.system(size: 9, weight: .black)).tracking(2)
                    .foregroundStyle(.white.opacity(0.5))
                Spacer()
                Text("2.5D PARALLAX")
                    .font(.system(size: 8, weight: .bold)).tracking(1.3)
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
        .padding(13)
        .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.08), lineWidth: 1))
    }

    private func layerItem(_ number: String, _ name: String) -> some View {
        VStack(spacing: 5) {
            Text(number).font(.system(size: 9, weight: .black, design: .monospaced))
                .foregroundStyle(.cyan.opacity(0.85))
            Text(name).font(.system(size: 7, weight: .bold)).tracking(0.5)
                .foregroundStyle(.white.opacity(0.48))
        }
        .frame(maxWidth: .infinity)
    }

    private var controlPanel: some View {
        VStack(spacing: 9) {
            HStack {
                Text("DEPTH")
                Spacer()
                Text(String(format: "%+.2f×", depth))
                    .monospacedDigit()
            }
            .font(.system(size: 8, weight: .black)).tracking(1.2)
            .foregroundStyle(.white.opacity(0.62))
            Slider(value: $depth, in: -3...3, step: 0.05)
                .tint(.cyan)

            HStack {
                Text("CONTOUR GLOW")
                Spacer()
                Text(String(format: "%.2f×", contourGlow))
                    .monospacedDigit()
            }
            .font(.system(size: 8, weight: .black)).tracking(1.2)
            .foregroundStyle(.white.opacity(0.62))
            Slider(value: $contourGlow, in: 0...3, step: 0.05)
                .tint(.purple)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.08), lineWidth: 1))
    }
}

// View-dependent foil: a moving diffraction field, fine lenticular bands and sparse glints.
// The supplied art remains visible; this is a lighting pass, not an opaque glass pane.
private struct HoloFoilSurface: View {
    let viewX: CGFloat
    let viewY: CGFloat

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: false)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            GeometryReader { proxy in
                let size = proxy.size
                ZStack {
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0.00),
                            .init(color: Color(red: 0.18, green: 0.88, blue: 1).opacity(0.22), location: 0.22),
                            .init(color: Color(red: 0.52, green: 0.30, blue: 1).opacity(0.24), location: 0.43),
                            .init(color: Color(red: 1, green: 0.34, blue: 0.72).opacity(0.20), location: 0.61),
                            .init(color: Color(red: 1, green: 0.82, blue: 0.34).opacity(0.14), location: 0.76),
                            .init(color: .clear, location: 1.00)
                        ],
                        startPoint: UnitPoint(x: 0.08 + viewX * 0.22 + sin(time * 0.24) * 0.08,
                                              y: 0.02 + viewY * 0.10),
                        endPoint: UnitPoint(x: 0.92 + viewX * 0.22 + sin(time * 0.24) * 0.08,
                                            y: 0.98 + viewY * 0.10)
                    )
                    .blendMode(.screen)

                    // A second narrow spectral reflection gives the foil a directional sweep.
                    LinearGradient(
                        colors: [.clear, .white.opacity(0.10), .cyan.opacity(0.16),
                                 .purple.opacity(0.12), .clear],
                        startPoint: UnitPoint(x: -0.35 + viewX * 0.35 + sin(time * 0.18) * 0.12, y: 0),
                        endPoint: UnitPoint(x: 0.42 + viewX * 0.35 + sin(time * 0.18) * 0.12, y: 1)
                    )
                    .blendMode(.screen)

                    LenticularFoilLines(viewX: viewX, viewY: viewY)
                        .opacity(0.34)

                    FoilGlints(time: time)
                        .frame(width: size.width, height: size.height)
                        .opacity(0.46)
                        .blendMode(.screen)

                    RadialGradient(
                        colors: [.white.opacity(0.12), .clear],
                        center: UnitPoint(x: 0.5 + viewX * 0.28, y: 0.42 + viewY * 0.25),
                        startRadius: 1,
                        endRadius: size.width * 0.52
                    )
                    .blendMode(.screen)
                }
                .frame(width: size.width, height: size.height)
                .clipped()
            }
        }
    }
}

private struct LenticularFoilLines: View {
    let viewX: CGFloat
    let viewY: CGFloat

    var body: some View {
        Canvas { context, size in
            var path = Path()
            let spacing: CGFloat = 3.2
            let shift = (viewX * 5 + viewY * 2).truncatingRemainder(dividingBy: spacing)
            stride(from: -spacing, through: size.height + spacing, by: spacing).forEach { y in
                path.move(to: CGPoint(x: 0, y: y + shift))
                path.addLine(to: CGPoint(x: size.width, y: y + shift))
            }
            context.stroke(path, with: .color(.white.opacity(0.22)), lineWidth: 0.42)
        }
    }
}

private struct FoilGlints: View {
    let time: TimeInterval

    var body: some View {
        Canvas { context, size in
            // Fixed seeds keep the foil grain stable while its highlights breathe.
            for index in 0..<34 {
                let seed = Double(index)
                let x = CGFloat((sin(seed * 127.1) * 43758.5453).truncatingRemainder(dividingBy: 1).magnitude)
                let y = CGFloat((sin(seed * 311.7 + 2.4) * 24634.6345).truncatingRemainder(dividingBy: 1).magnitude)
                let pulse = 0.5 + 0.5 * sin(time * (0.7 + seed.truncatingRemainder(dividingBy: 1.7)) + seed * 4.1)
                let radius = CGFloat(0.45 + pulse * 1.15)
                let rect = CGRect(x: x * size.width, y: y * size.height, width: radius * 2, height: radius * 2)
                context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.12 + pulse * 0.34)))
            }
        }
    }
}

#Preview {
    HoloTradingCardPage()
}
