
import SwiftUI

// MARK: - Brand Colors

private enum SimulatorColors {

    static let green = Color(
        red: 21.0 / 255,
        green: 67.0 / 255,
        blue: 38.0 / 255
    )

    static let lime = Color(
        red: 211.0 / 255,
        green: 249.0 / 255,
        blue: 84.0 / 255
    )

    static let cream = Color(
        red: 248.0 / 255,
        green: 250.0 / 255,
        blue: 247.0 / 255
    )
}

// MARK: - Palm States

private enum SimulatorMood: String, CaseIterable {

    case small
    case normal
    case growing
    case blooming
    case tired
    case wilted
    case annoyed

    var imageName: String {
        "palm_\(rawValue)"
    }

    var title: String {
        switch self {
        case .small: return "صغيرة"
        case .normal: return "طبيعية"
        case .growing: return "تنمو"
        case .blooming: return "مزدهرة"
        case .tired: return "متعبة"
        case .wilted: return "ذابلة"
        case .annoyed: return "منزعجة"
        }
    }

    var message: String {
        switch self {
        case .small:
            return "كل بداية صغيرة وراها نمو كبير 🌱"
        case .normal:
            return "نخلتك بخير، استمر على هالخطوة"
        case .growing:
            return "خطوة بخطوة، نخلتك تنمو مع تقدمك"
        case .blooming:
            return "يا سلام! نخلتك تزدهر مع تقدمك"
        case .tired:
            return "يوم هادي، وبكرة فرصة جديدة"
        case .wilted:
            return "نخلتك تحتاج شوية اهتمام"
        case .annoyed:
            return "خلّنا نرجع للتوازن بهدوء"
        }
    }
}

// MARK: - Palm Simulator

struct PalmSimulatorView: View {

    @State private var selectedMood: SimulatorMood = .normal

    var body: some View {

        ZStack {

            // Animated Background

            SimulatorAnimatedBackground()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {

                VStack(spacing: 0) {

                    // MARK: - Header

                    Text("محاكي حالات النخلة")
                        .font(.system(size: 25, weight: .bold))
                        .foregroundStyle(SimulatorColors.green)
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                        .padding(.top, 24)

                    Text("اختر حالة النخلة لمعاينتها")
                        .font(.system(size: 14))
                        .foregroundStyle(
                            SimulatorColors.green.opacity(0.7)
                        )
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                        .padding(.top, 8)

                    // MARK: - Large Animated Palm

                    SimulatorAnimatedPalm(
                        mood: selectedMood
                    )
                    .frame(height: 310)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)

                    // MARK: - Mood Message

                    Text(selectedMood.message)
                        .font(
                            .system(
                                size: 16,
                                weight: .semibold
                            )
                        )
                        .foregroundStyle(SimulatorColors.green)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)

                    // MARK: - Mood Title

                    Text(selectedMood.title)
                        .font(
                            .system(
                                size: 14,
                                weight: .medium
                            )
                        )
                        .foregroundStyle(SimulatorColors.green)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 9)
                        .background {
                            Capsule()
                                .fill(
                                    SimulatorColors.lime.opacity(0.5)
                                )
                        }
                        .padding(.top, 14)

                    // MARK: - Divider

                    Rectangle()
                        .fill(
                            SimulatorColors.green.opacity(0.12)
                        )
                        .frame(height: 1)
                        .padding(.vertical, 22)

                    // MARK: - Horizontal Character Scroll

                    Text("استكشف شخصيات نخلتك")
                        .font(
                            .system(
                                size: 18,
                                weight: .bold
                            )
                        )
                        .foregroundStyle(SimulatorColors.green)
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                        .padding(.bottom, 16)

                    ScrollView(
                        .horizontal,
                        showsIndicators: false
                    ) {

                        HStack(spacing: 12) {

                            ForEach(
                                SimulatorMood.allCases,
                                id: \.self
                            ) { mood in

                                Button {

                                    withAnimation(
                                        .easeInOut(duration: 0.25)
                                    ) {
                                        selectedMood = mood
                                    }

                                } label: {

                                    VStack(spacing: 10) {

                                        Image(mood.imageName)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(
                                                width: 105,
                                                height: 115
                                            )

                                        Text(mood.title)
                                            .font(
                                                .system(
                                                    size: 14,
                                                    weight: .semibold
                                                )
                                            )
                                            .foregroundStyle(
                                                SimulatorColors.green
                                            )
                                    }
                                    .frame(width: 125)
                                    .padding(.vertical, 14)
                                    .background {

                                        RoundedRectangle(
                                            cornerRadius: 18
                                        )
                                        .fill(
                                            selectedMood == mood
                                            ? SimulatorColors.lime.opacity(0.45)
                                            : .white.opacity(0.93)
                                        )
                                    }
                                    .overlay {

                                        RoundedRectangle(
                                            cornerRadius: 18
                                        )
                                        .stroke(
                                            selectedMood == mood
                                            ? SimulatorColors.green
                                            : .clear,
                                            lineWidth: 1.5
                                        )
                                    }
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(
                                    "حالة النخلة: \(mood.title)"
                                )
                                .accessibilityAddTraits(
                                    selectedMood == mood
                                    ? [.isSelected]
                                    : []
                                )
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    // MARK: - Scroll Hint

                    HStack(spacing: 6) {

                        Image(systemName: "hand.draw")
                            .font(.system(size: 13))

                        Text("اسحب لاستكشاف باقي الشخصيات")
                            .font(.system(size: 12))
                    }
                    .foregroundStyle(
                        SimulatorColors.green.opacity(0.6)
                    )
                    .padding(.top, 14)

                    Spacer(minLength: 30)
                }
                .padding(.horizontal, 16)
            }
        }
        .environment(
            \.layoutDirection,
            .rightToLeft
        )
    }
}

// MARK: - Animated Palm

private struct SimulatorAnimatedPalm: View {

    let mood: SimulatorMood

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    var body: some View {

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

                Image(mood.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 290)
                    .rotationEffect(
                        .degrees(
                            sin(time * 1.2) * 2.2
                        ),
                        anchor: .bottom
                    )
                    .offset(
                        y: sin(time * 1.6) * 5
                    )
                    .id(mood)
                    .transition(.opacity)

                // Original sparkle effects

                if mood == .growing ||
                    mood == .blooming {

                    Image("sparkle_01")
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: 38,
                            height: 38
                        )
                        .offset(
                            x: -105,
                            y: -90 + sin(time * 2) * 8
                        )

                    Image("sparkle_02")
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: 30,
                            height: 30
                        )
                        .offset(
                            x: 110,
                            y: -55 + cos(time * 2) * 8
                        )
                }
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
        }
    }
}

// MARK: - Animated Background

private struct SimulatorAnimatedBackground: View {

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    var body: some View {

        GeometryReader { geometry in

            TimelineView(
                .animation(
                    minimumInterval: 1.0 / 20.0,
                    paused: reduceMotion
                )
            ) { timeline in

                let time = reduceMotion
                    ? 0.0
                    : timeline.date.timeIntervalSinceReferenceDate

                ZStack {

                    SimulatorColors.cream

                    glow(
                        color: SimulatorColors.lime.opacity(0.90),
                        size: geometry.size.width * 1.25
                    )
                    .position(
                        x: geometry.size.width
                            + sin(time * 0.75) * 65,
                        y: 25 + cos(time * 0.65) * 55
                    )

                    glow(
                        color: SimulatorColors.green.opacity(0.22),
                        size: geometry.size.width * 1.15
                    )
                    .position(
                        x: sin(time * 0.6) * 60,
                        y: 90 + cos(time * 0.7) * 60
                    )

                    glow(
                        color: SimulatorColors.lime.opacity(0.75),
                        size: geometry.size.width * 1.35
                    )
                    .position(
                        x: 20 + cos(time * 0.7) * 70,
                        y: geometry.size.height - 20
                            + sin(time * 0.65) * 60
                    )
                }
                .frame(
                    width: geometry.size.width,
                    height: geometry.size.height
                )
                .clipped()
            }
        }
        .allowsHitTesting(false)
    }

    private func glow(
        color: Color,
        size: CGFloat
    ) -> some View {

        Circle()
            .fill(
                RadialGradient(
                    colors: [
                        color.opacity(0.85),
                        color.opacity(0.42),
                        .clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: size / 2
                )
            )
            .frame(
                width: size,
                height: size
            )
    }
}

// MARK: - Preview

#Preview {
    PalmSimulatorView()
}

