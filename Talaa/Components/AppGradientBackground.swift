import SwiftUI

// خلفية القريدينت المتحركة (نفس خلفية شاشة النخلة) — تُستخدم في كل الصفحات
struct AppGradientBackground: View {

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    private let lime = Color(hex: "D3F954")

    var body: some View {
        GeometryReader { geo in
            TimelineView(
                .animation(
                    minimumInterval: 1.0 / 20.0,
                    paused: reduceMotion
                )
            ) { timeline in

                let t = reduceMotion
                    ? 0.0
                    : timeline.date.timeIntervalSinceReferenceDate

                ZStack {
                    Color.appBackground

                    // أعلى اليمين
                    glow(color: lime.opacity(0.90), size: geo.size.width * 1.25)
                        .position(
                            x: geo.size.width + sin(t * 0.75) * 65,
                            y: 25 + cos(t * 0.65) * 55
                        )

                    // أعلى اليسار
                    glow(color: Color.appPrimary.opacity(0.22), size: geo.size.width * 1.15)
                        .position(
                            x: sin(t * 0.6) * 60,
                            y: 90 + cos(t * 0.7) * 60
                        )

                    // أسفل اليسار
                    glow(color: lime.opacity(0.75), size: geo.size.width * 1.35)
                        .position(
                            x: 20 + cos(t * 0.7) * 70,
                            y: geo.size.height - 20 + sin(t * 0.65) * 60
                        )
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private func glow(color: Color, size: CGFloat) -> some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [color.opacity(0.85), color.opacity(0.42), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: size / 2
                )
            )
            .frame(width: size, height: size)
    }
}

#Preview {
    AppGradientBackground()
}
