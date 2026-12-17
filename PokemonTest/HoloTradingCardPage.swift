import SwiftUI
import UIKit
import AVFoundation
import CoreImage
import CoreVideo

private enum FoilStyle: String, CaseIterable, Identifiable {
    case smooth = "Smooth", hairline = "Hairline", pillar = "Pillar beams", crosshatch = "Crosshatch"
    case crackedIce = "Cracked ice", glitter = "Glitter", ripple = "Water ripple", catEye = "Cat eye"
    var id: String { rawValue }
    var index: Float { Float(Self.allCases.firstIndex(of: self) ?? 0) }
}
private enum FoilMask: String, CaseIterable, Identifiable {
    case full = "Full face", art = "Art window", reverse = "Reverse holo"
    var id: String { rawValue }
}

struct HoloTradingCardPage: View {
    @State private var style: FoilStyle = .smooth
    @State private var mask: FoilMask = .full
    @State private var intensity = 0.72
    @State private var scale = 1.0
    @State private var relief = 0.48
    @State private var pointer = CGPoint(x: 0.5, y: 0.5)
    @State private var dragging = false
    @State private var back = false
    @State private var autoRotate = false
    @State private var autoAngle = 0.0
    @State private var exportImage: UIImage?
    @State private var showShare = false
    @State private var isExportingMovie = false
    @State private var movieShareURL: URL?
    @State private var showMovieShare = false
    @State private var shaderTimeOverride: Float? = nil

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color(red: 0.018, green: 0.025, blue: 0.055).ignoresSafeArea()
                RadialGradient(colors: [.cyan.opacity(0.15), .purple.opacity(0.07), .clear],
                               center: .init(x: 0.5, y: 0.32), startRadius: 8, endRadius: 430).ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 19) {
                        header
                        card(width: min(330, geo.size.width - 52))
                        Text("DRAG TO TILT   ·   TAP TO FLIP   ·   AUTO ROTATE")
                            .font(.system(size: 8, weight: .bold)).tracking(1.15)
                            .foregroundStyle(.white.opacity(0.42))
                        stylePanel
                        maskPanel
                        parameterPanel
                        HStack(spacing: 8) {
                            Button(action: exportPNG) {
                                Label("PNG", systemImage: "square.and.arrow.up")
                                    .font(.system(size: 9, weight: .black))
                                    .frame(maxWidth: .infinity).padding(.vertical, 13)
                                    .background(.cyan.opacity(0.17), in: RoundedRectangle(cornerRadius: 11))
                            }
                            Button { Task { await exportMovie() } } label: {
                                Label(isExportingMovie ? "RENDERING" : "VIDEO", systemImage: "video")
                                    .font(.system(size: 9, weight: .black))
                                    .frame(maxWidth: .infinity).padding(.vertical, 13)
                                    .background(.purple.opacity(0.18), in: RoundedRectangle(cornerRadius: 11))
                            }.disabled(isExportingMovie)
                            Button { autoRotate.toggle() } label: {
                                Image(systemName: "gyroscope")
                                    .frame(width: 42, height: 40)
                                    .background(autoRotate ? .cyan.opacity(0.18) : .white.opacity(0.06), in: RoundedRectangle(cornerRadius: 11))
                            }
                        }
                        .buttonStyle(.plain).tint(.white)
                        Text("SWIFTUI INTERACTION  ·  METAL DIFFRACTION  ·  ORIGINAL ARTWORK")
                            .font(.system(size: 7, weight: .bold)).tracking(1)
                            .foregroundStyle(.white.opacity(0.24))
                    }
                    .padding(.horizontal, 22).padding(.top, 14).padding(.bottom, 30)
                    .frame(maxWidth: 520).frame(maxWidth: .infinity)
                }
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showShare) {
            if let exportImage { ShareSheet(items: [exportImage]).ignoresSafeArea() }
        }
        .sheet(isPresented: $showMovieShare) {
            if let movieShareURL { ShareSheet(items: [movieShareURL]).ignoresSafeArea() }
        }
        .onChange(of: autoRotate) { _, enabled in
            if enabled {
                withAnimation(.linear(duration: 7).repeatForever(autoreverses: false)) { autoAngle = 360 }
            } else { autoAngle = 0 }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Label("HOLO LAB", systemImage: "sparkles.rectangle.stack")
                    .font(.system(size: 13, weight: .black, design: .rounded)).tracking(2.2).foregroundStyle(.white)
                Text("REALTIME HOLOGRAPHIC CARD STUDIO")
                    .font(.system(size: 8, weight: .bold)).tracking(1.6).foregroundStyle(.white.opacity(0.38))
            }
            Spacer()
            Text(back ? "BACK SIDE" : "FRONT SIDE")
                .font(.system(size: 8, weight: .black)).tracking(1)
                .padding(.horizontal, 10).padding(.vertical, 8)
                .background(.white.opacity(0.06), in: Capsule())
        }
    }

    private func card(width: CGFloat) -> some View {
        let height = width * 1.43
        return cardFace(width: width, height: height)
            .frame(width: width, height: height)
            .rotation3DEffect(.degrees(dragging ? Double((pointer.y - 0.5) * -34) : 0),
                              axis: (x: 1, y: 0, z: 0), perspective: 0.58)
            .rotation3DEffect(.degrees(dragging ? Double((pointer.x - 0.5) * 42) : autoAngle),
                              axis: (x: 0, y: 1, z: 0), perspective: 0.58)
            .scaleEffect(dragging ? 1.025 : 1)
            .shadow(color: .cyan.opacity(0.17), radius: 28, x: -8, y: 16)
            .shadow(color: .purple.opacity(0.16), radius: 30, x: 8, y: 18)
            .contentShape(RoundedRectangle(cornerRadius: 24))
            .gesture(DragGesture(minimumDistance: 3).onChanged { value in
                dragging = true
                pointer = CGPoint(x: min(max(value.location.x / width, 0), 1),
                                  y: min(max(value.location.y / height, 0), 1))
            }.onEnded { _ in
                withAnimation(.spring(response: 0.65, dampingFraction: 0.72)) {
                    dragging = false; pointer = CGPoint(x: 0.5, y: 0.5)
                }
            })
            .onTapGesture { withAnimation(.spring(response: 0.65, dampingFraction: 0.78)) { back.toggle() } }
    }

    @ViewBuilder private func cardFace(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            if back {
                ZStack {
                    LinearGradient(colors: [Color(red: 0.04, green: 0.09, blue: 0.2),
                                            Color(red: 0.12, green: 0.055, blue: 0.23),
                                            Color(red: 0.025, green: 0.045, blue: 0.11)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                    Circle().stroke(.cyan.opacity(0.38), lineWidth: 1).frame(width: width * 0.76)
                    Circle().stroke(.purple.opacity(0.35), lineWidth: 1).frame(width: width * 0.58)
                    VStack {
                        HStack { Text("HOLO LAB").font(.system(size: 12, weight: .black)).tracking(3); Spacer(); Text("001 / 999") }
                        Spacer()
                        Image(systemName: "circle.hexagongrid.fill").font(.system(size: width * 0.25, weight: .ultraLight))
                            .symbolRenderingMode(.palette).foregroundStyle(.cyan, .purple)
                        Spacer()
                        Text("ILLUSTRATED COLLECTION").font(.system(size: 9, weight: .black)).tracking(2)
                        Text("TURN THE CARD TO DISCOVER").font(.system(size: 7)).tracking(1.5)
                    }.foregroundStyle(.white.opacity(0.8)).padding(22)
                }
            } else {
                ZStack {
                    Image("CardBackground").resizable().scaledToFill().frame(width: width, height: height).clipped()
                        .offset(x: (0.5 - pointer.x) * (dragging ? 18 : 0), y: (0.5 - pointer.y) * (dragging ? 14 : 0))
                    LinearGradient(colors: [.black.opacity(0.03), .clear, .black.opacity(0.22)], startPoint: .top, endPoint: .bottom)
                    Image("CardSubject").resizable().scaledToFit()
                        .frame(width: width * 0.98, height: height * 0.88)
                        .offset(x: (pointer.x - 0.5) * (dragging ? 28 : 0),
                                y: height * 0.012 + (pointer.y - 0.5) * (dragging ? 22 : 0))
                    foil(width: width, height: height)
                    typography(width: width)
                    // Keep the supplied frame PNG in its original colors, at the card's
                    // exact coordinate origin, and above the character and foil layers.
                    Image("CardFrame").resizable().scaledToFill()
                        .frame(width: width, height: height).clipped().allowsHitTesting(false)
                }
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(.white.opacity(0.24), lineWidth: 1))
        .animation(.spring(response: 0.55, dampingFraction: 0.8), value: back)
    }

    private func foil(width: CGFloat, height: CGFloat) -> some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: false)) { timeline in
            Rectangle().fill(.white)
                .colorEffect(ShaderLibrary.default.holoFoil(
                    .float2(Float(width), Float(height)),
                    .float2(Float(pointer.x), Float(pointer.y)),
                    .float(style.index), .float(Float(intensity)),
                    .float(Float(scale)), .float(Float(relief)),
                    .float(shaderTimeOverride ?? Float(timeline.date.timeIntervalSinceReferenceDate))
                ))
                .opacity(0.92)
                .mask {
                    switch mask {
                    case .full: Rectangle()
                    case .art:
                        Image("CardSubject").resizable().scaledToFit()
                            .frame(width: width * 0.98, height: height * 0.88).offset(y: height * 0.012)
                    case .reverse:
                        Rectangle().overlay {
                            Image("CardSubject").resizable().scaledToFit()
                                .frame(width: width * 0.98, height: height * 0.88)
                                .offset(y: height * 0.012).blendMode(.destinationOut)
                        }.compositingGroup()
                    }
                }
                .blendMode(.screen)
        }
    }

    private func typography(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("CELESTIAL SERIES").font(.system(size: width * 0.022, weight: .black)).tracking(2)
                    Text("ARCANE SPARK").font(.system(size: width * 0.061, weight: .black, design: .rounded))
                }
                Spacer()
                Text("EX").font(.system(size: width * 0.047, weight: .black))
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(LinearGradient(colors: [.cyan.opacity(0.7), .purple.opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing), in: Capsule())
            }
            Spacer()
            HStack { Label("PS 180", systemImage: "heart.fill"); Spacer(); Text("NO. 001") }
                .font(.system(size: width * 0.027, weight: .bold))
            Spacer()
            VStack(alignment: .leading, spacing: 6) {
                Rectangle().fill(.white.opacity(0.55)).frame(height: 0.7)
                HStack { Label("CRYSTAL SURGE", systemImage: "bolt.fill"); Spacer(); Text("120") }
                    .font(.system(size: width * 0.03, weight: .black))
                Text("Ancient energy awakens within the luminous crystal core.")
                    .font(.system(size: width * 0.023, weight: .medium)).foregroundStyle(.white.opacity(0.76))
                HStack { Text("ILLUSTRATION RARE"); Spacer(); Text("HOLO LAB · ORIGINAL") }
                    .font(.system(size: width * 0.018, weight: .bold)).tracking(0.8)
                    .foregroundStyle(.white.opacity(0.6)).padding(.top, 4)
            }
        }
        .foregroundStyle(.white).padding(width * 0.058).allowsHitTesting(false)
    }

    private var stylePanel: some View {
        VStack(alignment: .leading, spacing: 11) {
            sectionTitle("FOIL MATERIAL", note: "8 diffraction patterns")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(FoilStyle.allCases) { item in
                    Button { style = item } label: {
                        HStack(spacing: 7) {
                            Circle().fill(AngularGradient(colors: [.cyan, .purple, .pink, .yellow, .cyan], center: .center)).frame(width: 15, height: 15)
                            Text(item.rawValue).font(.system(size: 10, weight: .semibold))
                            Spacer()
                            if style == item { Image(systemName: "checkmark.circle.fill").foregroundStyle(.cyan) }
                        }
                        .foregroundStyle(style == item ? .white : .white.opacity(0.58))
                        .padding(10).background(style == item ? .cyan.opacity(0.12) : .white.opacity(0.045), in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(style == item ? .cyan.opacity(0.45) : .white.opacity(0.07), lineWidth: 1))
                    }.buttonStyle(.plain)
                }
            }
        }.panel()
    }

    private var maskPanel: some View {
        VStack(alignment: .leading, spacing: 11) {
            sectionTitle("HOLO MASK", note: "Choose where foil appears")
            HStack(spacing: 7) {
                ForEach(FoilMask.allCases) { item in
                    Button { mask = item } label: {
                        Text(item.rawValue).font(.system(size: 9, weight: .bold))
                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                            .foregroundStyle(mask == item ? .white : .white.opacity(0.5))
                            .background(mask == item ? .purple.opacity(0.24) : .white.opacity(0.045), in: RoundedRectangle(cornerRadius: 9))
                    }.buttonStyle(.plain)
                }
            }
        }.panel()
    }

    private var parameterPanel: some View {
        VStack(spacing: 14) {
            sectionTitle("MATERIAL PARAMETERS", note: "Live Metal rendering")
            sliderRow("FOIL INTENSITY", value: $intensity, range: 0...1.5)
            sliderRow("TEXTURE SCALE", value: $scale, range: 0.35...2.5)
            sliderRow("RELIEF / SPECULAR", value: $relief, range: 0...1)
        }.panel()
    }

    private func sliderRow(_ title: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text(title).font(.system(size: 8, weight: .black)).tracking(1.1)
                Spacer()
                Text(String(format: "%.2f×", value.wrappedValue))
                    .font(.system(size: 9, weight: .bold, design: .monospaced)).foregroundStyle(.cyan)
            }
            Slider(value: value, in: range).tint(.cyan)
        }
    }

    private func sectionTitle(_ title: String, note: String) -> some View {
        HStack {
            Text(title).font(.system(size: 9, weight: .black)).tracking(1.5)
            Spacer()
            Text(note).font(.system(size: 8)).foregroundStyle(.white.opacity(0.34))
        }.foregroundStyle(.white.opacity(0.76))
    }

    private func exportPNG() {
        let renderer = ImageRenderer(content: cardFace(width: 900, height: 1287).frame(width: 900, height: 1287)
            .environment(\.colorScheme, .dark))
        renderer.scale = 1
        if let image = renderer.uiImage { exportImage = image; showShare = true }
    }

    @MainActor
    private func exportMovie() async {
        guard !isExportingMovie else { return }
        isExportingMovie = true
        let savedBack = back
        let savedPointer = pointer
        let savedTime = shaderTimeOverride
        let savedAuto = autoRotate
        autoRotate = false
        back = false
        let output = FileManager.default.temporaryDirectory
            .appendingPathComponent("HoloCard-\(UUID().uuidString).mov")
        do {
            let width = 900, height = 1287
            let fps: Int32 = 30
            let writer = try AVAssetWriter(outputURL: output, fileType: .mov)
            let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
                AVVideoCodecKey: AVVideoCodecType.h264,
                AVVideoWidthKey: width,
                AVVideoHeightKey: height
            ])
            input.expectsMediaDataInRealTime = false
            let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
                kCVPixelBufferWidthKey as String: width,
                kCVPixelBufferHeightKey as String: height,
                kCVPixelBufferCGImageCompatibilityKey as String: true,
                kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
            ])
            guard writer.canAdd(input) else { throw NSError(domain: "HoloExport", code: 1) }
            writer.add(input)
            guard writer.startWriting() else { throw writer.error ?? NSError(domain: "HoloExport", code: 2) }
            writer.startSession(atSourceTime: .zero)
            let ciContext = CIContext()

            for frame in 0..<90 {
                while !input.isReadyForMoreMediaData { try await Task.sleep(for: .milliseconds(5)) }
                let t = Double(frame) / 90.0
                pointer = CGPoint(x: 0.5 + 0.34 * sin(t * .pi * 2),
                                  y: 0.5 + 0.28 * cos(t * .pi * 2))
                shaderTimeOverride = Float(t * 3.0)
                let renderer = ImageRenderer(content:
                    cardFace(width: CGFloat(width), height: CGFloat(height))
                        .frame(width: CGFloat(width), height: CGFloat(height))
                        .environment(\.colorScheme, .dark)
                )
                renderer.scale = 1
                guard let cgImage = renderer.cgImage, let pool = adaptor.pixelBufferPool else {
                    throw NSError(domain: "HoloExport", code: 3)
                }
                var candidate: CVPixelBuffer?
                CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &candidate)
                guard let buffer = candidate else { throw NSError(domain: "HoloExport", code: 4) }
                ciContext.render(CIImage(cgImage: cgImage), to: buffer)
                let pts = CMTime(value: Int64(frame), timescale: fps)
                guard adaptor.append(buffer, withPresentationTime: pts) else {
                    throw writer.error ?? NSError(domain: "HoloExport", code: 5)
                }
            }
            input.markAsFinished()
            await withCheckedContinuation { continuation in
                writer.finishWriting { continuation.resume() }
            }
            guard writer.status == .completed else { throw writer.error ?? NSError(domain: "HoloExport", code: 6) }
            movieShareURL = output
            showMovieShare = true
        } catch {
            print("Holo movie export failed: \(error.localizedDescription)")
        }
        back = savedBack
        pointer = savedPointer
        shaderTimeOverride = savedTime
        autoRotate = savedAuto
        isExportingMovie = false
    }
}

private struct PanelModifier: ViewModifier {
    func body(content: Content) -> some View {
        content.padding(14).background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 15))
            .overlay(RoundedRectangle(cornerRadius: 15).stroke(.white.opacity(0.075), lineWidth: 1))
    }
}
private extension View { func panel() -> some View { modifier(PanelModifier()) } }

private struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

#Preview { HoloTradingCardPage() }
