import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            Color(red: 0.025, green: 0.035, blue: 0.065).ignoresSafeArea()

            RadialGradient(
                colors: [Color.purple.opacity(0.22), .clear],
                center: .topTrailing,
                startRadius: 10,
                endRadius: 460
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 25) {
                    header

                    VStack(alignment: .leading, spacing: 9) {
                        Text("THE HOLOGRAPHIC EXPERIENCE")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .tracking(2.8)
                            .foregroundStyle(.cyan.opacity(0.8))

                        Text("Cards with\ndepth & light.")
                            .font(.system(size: 39, weight: .semibold, design: .rounded))
                            .tracking(-1.8)
                            .foregroundStyle(.white)

                        Text("Tilt your device or drag the card. Watch the foil, light and layers react.")
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.55))
                    }

                    HoloCardView()
                        .frame(height: 490)
                        .padding(.top, 2)

                    HStack(spacing: 10) {
                        featurePill(icon: "gyroscope", title: "GYRO TILT")
                        featurePill(icon: "hand.draw", title: "TOUCH")
                        featurePill(icon: "square.3.layers.3d", title: "PARALLAX")
                        featurePill(icon: "sparkles", title: "HOLO FOIL")
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("BUILT FOR COLLECTORS")
                            .font(.system(size: 9, weight: .bold))
                            .tracking(2)
                            .foregroundStyle(.white.opacity(0.38))
                        Text("A native SwiftUI + Metal prototype. Move your iPhone to tilt the card with Core Motion, or drag it directly. Replace the demo artwork with your own layered card images to create a deeper 2.5D effect.")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.48))
                            .lineSpacing(4)
                    }
                    .padding(.top, 4)
                    .padding(.bottom, 32)
                }
                .padding(.horizontal, 22)
                .padding(.top, 22)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack {
            HStack(spacing: 9) {
                Image(systemName: "square.stack.3d.up.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(
                        LinearGradient(colors: [.cyan, .purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                VStack(alignment: .leading, spacing: 2) {
                    Text("POKÉMON TEST")
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .tracking(2)
                        .foregroundStyle(.white)
                    Text("HOLO LAB")
                        .font(.system(size: 8, weight: .bold))
                        .tracking(2.5)
                        .foregroundStyle(.white.opacity(0.38))
                }
            }
            Spacer()
            Text("PROTOTYPE 01")
                .font(.system(size: 8, weight: .bold))
                .tracking(1.4)
                .foregroundStyle(.white.opacity(0.42))
                .padding(.horizontal, 11)
                .padding(.vertical, 8)
                .background(.white.opacity(0.06), in: Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.1), lineWidth: 1))
        }
    }

    private func featurePill(icon: String, title: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .semibold))
            Text(title)
                .font(.system(size: 8, weight: .bold))
                .tracking(1)
        }
        .foregroundStyle(.white.opacity(0.72))
        .padding(.horizontal, 11)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity)
        .background(.white.opacity(0.055), in: Capsule())
        .overlay(Capsule().stroke(.white.opacity(0.09), lineWidth: 1))
    }
}

#Preview {
    ContentView()
}
