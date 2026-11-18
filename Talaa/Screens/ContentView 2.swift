
import SwiftUI

struct WelcomeView: View {

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    private let cream = Color(
        red: 255.0 / 255,
        green: 252.0 / 255,
        blue: 245.0 / 255
    )

    private let lime = Color(
        red: 211.0 / 255,
        green: 249.0 / 255,
        blue: 84.0 / 255
    )

    private let green = Color(
        red: 144.0 / 255,
        green: 196.0 / 255,
        blue: 134.0 / 255
    )

    var body: some View {
        GeometryReader { geo in
            TimelineView(
                .animation(
                    minimumInterval: 1.0 / 30.0,
                    paused: reduceMotion
                )
            ) { timeline in

                let time = reduceMotion
                    ? 0.0
                    : timeline.date.timeIntervalSinceReferenceDate

                let wave1 = sin(time * 1.5)
                let wave2 = cos(time * 1.3)
                let wave3 = sin(time * 1.8)

                ZStack {
                    cream

                    // أعلى اليمين
                    edgeGlow(
                        color: lime,
                        width: geo.size.width * 0.85,
                        height: geo.size.height * 0.40,
                        strength: 0.75
                    )
                    .position(
                        x: geo.size.width + 10 + wave1 * 42,
                        y: -10 + wave2 * 35
                    )

                    // أعلى اليسار
                    edgeGlow(
                        color: green,
                        width: geo.size.width * 0.80,
                        height: geo.size.height * 0.38,
                        strength: 0.65
                    )
                    .position(
                        x: -10 + wave2 * 40,
                        y: -15 + wave3 * 30
                    )

                    // أسفل اليمين
                    edgeGlow(
                        color: green,
                        width: geo.size.width * 0.95,
                        height: geo.size.height * 0.42,
                        strength: 0.70
                    )
                    .position(
                        x: geo.size.width + wave3 * 45,
                        y: geo.size.height + wave1 * 30
                    )

                    // أسفل اليسار
                    edgeGlow(
                        color: lime,
                        width: geo.size.width * 0.90,
                        height: geo.size.height * 0.42,
                        strength: 0.75
                    )
                    .position(
                        x: wave1 * 45,
                        y: geo.size.height + wave2 * 35
                    )

                    // وسط نظيف للشعار
                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [
                                    cream.opacity(0.98),
                                    cream.opacity(0.85),
                                    cream.opacity(0.0)
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: geo.size.width * 0.65
                            )
                        )
                        .frame(
                            width: geo.size.width * 1.2,
                            height: geo.size.height * 0.52
                        )
                        .position(
                            x: geo.size.width / 2,
                            y: geo.size.height / 2
                        )

                    // شعار طلّع
                    Image("tal_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geo.size.width * 0.58)
                        .position(
                            x: geo.size.width / 2,
                            y: geo.size.height / 2
                        )
                }
                .frame(
                    width: geo.size.width,
                    height: geo.size.height
                )
                .clipped()
            }
        }
        .ignoresSafeArea()
    }

    private func edgeGlow(
        color: Color,
        width: CGFloat,
        height: CGFloat,
        strength: Double
    ) -> some View {
        Ellipse()
            .fill(
                RadialGradient(
                    colors: [
                        color.opacity(strength),
                        color.opacity(strength * 0.55),
                        color.opacity(strength * 0.15),
                        .clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: max(width, height) * 0.52
                )
            )
            .frame(width: width, height: height)
            .blur(radius: 24)
    }
}

#Preview {
    WelcomeView()
}
