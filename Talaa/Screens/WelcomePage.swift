
import SwiftUI

// MARK: - Welcome Page

struct WelcomePage: View {

    let onNext: () -> Void

    var body: some View {

        ZStack {

            // Original background
            Color.appBackground
                .ignoresSafeArea()

            // Palm animation and Riyal rain
            WelcomePalmAnimation()
                .ignoresSafeArea()
                .allowsHitTesting(false)

            // Original welcome design
            VStack(spacing: 8) {

                Text("خلّ نخلتك تكبر\nمع كل ريال توفّره")
                    .font(.system(size: 29, weight: .bold))
                    .lineSpacing(6)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.appPrimary)

                Text("مصروفك اليومي ينحسب لحاله")
                    .font(.system(size: 17))
                    .foregroundStyle(
                        Color.appPrimary.opacity(0.8)
                    )

                Spacer()

                PrimaryButton(
                    title: "ابدأ",
                    action: onNext
                )

            }
            .padding(.horizontal, 16)
            .padding(.top, 40)
            .padding(.bottom, 60)
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
        }
    }
}

// MARK: - Palm Animation

private struct WelcomePalmAnimation: View {

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    private let gold = Color(
        red: 212.0 / 255.0,
        green: 175.0 / 255.0,
        blue: 55.0 / 255.0
    )

    private let riyalCount = 28

    @State private var startDate = Date()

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
                    : max(
                        0.0,
                        timeline.date.timeIntervalSince(startDate)
                    )

                let width = geometry.size.width
                let height = geometry.size.height

                ZStack {

                    // MARK: - Golden Riyal Rain

                    ForEach(
                        0..<riyalCount,
                        id: \.self
                    ) { index in

                        riyalDrop(
                            index: index,
                            time: time,
                            width: width,
                            height: height
                        )
                    }

                    // MARK: - Blooming Palm

                    Image("palm_blooming")
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: min(width * 0.98, 390),
                            height: 400
                        )
                        .rotationEffect(
                            .degrees(
                                sin(time * 0.95) * 2.5
                            ),
                            anchor: .bottom
                        )
                        .scaleEffect(
                            x: 1 + sin(time * 1.25) * 0.012,
                            y: 1 + cos(time * 1.25) * 0.008,
                            anchor: .bottom
                        )
                        .offset(
                            y: sin(time * 1.3) * 5
                        )
                        .position(
                            x: width / 2,
                            y: height / 2
                        )
                }
                .frame(
                    width: width,
                    height: height
                )
                .clipped()
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityLabel(
            "نخلة طلّع المزدهرة مع مطر الريالات الذهبية"
        )
    }

    // MARK: - Falling Riyal

    private func riyalDrop(
        index: Int,
        time: Double,
        width: CGFloat,
        height: CGFloat
    ) -> some View {

        let baseSpeed = 65.0
            + Double((index * 19) % 75)

        let travelDistance = Double(height) + 100.0

        let duration = travelDistance / baseSpeed

        let offset = Double(index) * 0.73

        let totalTime = time + offset

        let cycle = Int(
            floor(totalTime / duration)
        )

        let progress = (
            totalTime.truncatingRemainder(
                dividingBy: duration
            )
        ) / duration

        // Random values for every fall

        let xSeed = randomValue(
            index: index,
            cycle: cycle,
            salt: 11
        )

        let sizeSeed = randomValue(
            index: index,
            cycle: cycle,
            salt: 23
        )

        let driftSeed = randomValue(
            index: index,
            cycle: cycle,
            salt: 37
        )

        let opacitySeed = randomValue(
            index: index,
            cycle: cycle,
            salt: 49
        )

        let speedSeed = randomValue(
            index: index,
            cycle: cycle,
            salt: 61
        )

        // MARK: - Position

        let xPosition = width * CGFloat(
            0.08 + xSeed * 0.84
        )

        let driftAmount = 8.0 + driftSeed * 22.0

        let drift = sin(
            time * (0.7 + speedSeed)
            + Double(index) * 1.7
        ) * driftAmount

        let x = xPosition + CGFloat(drift)

        let y = -50.0 + progress * travelDistance

        // MARK: - Size

        let size = CGFloat(
            12.0 + sizeSeed * 18.0
        )

        // MARK: - Opacity

        let fadeIn = min(
            1.0,
            progress * 12.0
        )

        let fadeOut = min(
            1.0,
            (1.0 - progress) * 12.0
        )

        let opacity = min(
            fadeIn,
            fadeOut
        ) * (0.55 + opacitySeed * 0.35)

        // MARK: - Golden Saudi Riyal Logo

        return Image("SaudiRiyal")
            .resizable()
            .renderingMode(.template)
            .scaledToFit()
            .foregroundStyle(gold)
            .frame(
                width: size,
                height: size
            )
            .opacity(opacity)
            .position(
                x: x,
                y: CGFloat(y)
            )
    }

    // MARK: - Random Generator

    private func randomValue(
        index: Int,
        cycle: Int,
        salt: Int
    ) -> Double {

        let value = sin(
            Double(index + 1) * 127.1
            + Double(cycle + 1) * 311.7
            + Double(salt) * 74.7
        ) * 43758.5453

        return value - floor(value)
    }
}

// MARK: - Preview

#Preview {
    WelcomePage { }
}
