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

                let width = geometry.size.width
                let height = geometry.size.height

                ZStack {

                    // Main cream background
                    cream

                    // Lime glow - top right
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    lime.opacity(0.52),
                                    lime.opacity(0.23),
                                    .clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 260
                            )
                        )
                        .frame(width: 520, height: 520)
                        .position(
                            x: width * 0.80
                                + sin(time * 0.45) * 75,
                            y: height * 0.18
                                + cos(time * 0.40) * 70
                        )

                    // Dark green glow - middle left
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    green.opacity(0.14),
                                    green.opacity(0.06),
                                    .clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 280
                            )
                        )
                        .frame(width: 560, height: 560)
                        .position(
                            x: width * 0.15
                                + cos(time * 0.38) * 65,
                            y: height * 0.45
                                + sin(time * 0.43) * 75
                        )

                    // Lime glow - bottom
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    lime.opacity(0.43),
                                    lime.opacity(0.19),
                                    .clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 300
                            )
                        )
                        .frame(width: 600, height: 600)
                        .position(
                            x: width * 0.65
                                + sin(time * 0.35) * 80,
                            y: height * 0.88
                                + cos(time * 0.42) * 70
                        )
                }
                .frame(width: width, height: height)
                .clipped()
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview {
    TalAnimatedBackground()
}
