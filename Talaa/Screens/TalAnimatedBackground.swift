
import SwiftUI

struct TalAnimatedBackground: View {

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    private let green = Color(
        red: 21.0 / 255,
        green: 67.0 / 255,
        blue: 38.0 / 255
    )

    private let lime = Color(
        red: 211.0 / 255,
        green: 249.0 / 255,
        blue: 84.0 / 255
    )

    private let cream = Color(
        red: 248.0 / 255,
        green: 250.0 / 255,
        blue: 247.0 / 255
    )

    var body: some View {
        GeometryReader { geometry in
            TimelineView(
                .animation(
                    minimumInterval: 1.0 / 30.0,
                    paused: reduceMotion
                )
            ) { timeline in

                let time = reduceMotion
                    ? 0.0
                    : timeline.date.timeIntervalSinceReferenceDate

                ZStack {
                    cream

                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    lime.opacity(0.95),
                                    lime.opacity(0.45),
                                    .clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 280
                            )
                        )
                        .frame(width: 560, height: 560)
                        .position(
                            x: geometry.size.width * 0.85
                                + sin(time * 0.7) * 100,
                            y: geometry.size.height * 0.15
                                + cos(time * 0.6) * 100
                        )

                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    green.opacity(0.30),
                                    green.opacity(0.12),
                                    .clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 260
                            )
                        )
                        .frame(width: 520, height: 520)
                        .position(
                            x: geometry.size.width * 0.15
                                + cos(time * 0.5) * 90,
                            y: geometry.size.height * 0.35
                                + sin(time * 0.7) * 90
                        )

                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    lime.opacity(0.75),
                                    lime.opacity(0.25),
                                    .clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 300
                            )
                        )
                        .frame(width: 600, height: 600)
                        .position(
                            x: geometry.size.width * 0.65
                                + sin(time * 0.45) * 100,
                            y: geometry.size.height * 0.90
                                + cos(time * 0.55) * 90
                        )
                }
                .frame(
                    width: geometry.size.width,
                    height: geometry.size.height
                )
                .clipped()
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

#Preview {
    TalAnimatedBackground()
}
