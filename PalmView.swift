
import SwiftUI

// MARK: - بيانات النخلة

struct DailyPalmData {
    var dailyBudget: Double
    var spentToday: Double
    var savedToday: Double
    var savingStreakDays: Int
    var goalProgress: Double

    static let preview = DailyPalmData(
        dailyBudget: 250,
        spentToday: 120,
        savedToday: 80,
        savingStreakDays: 3,
        goalProgress: 0.80
    )
}

// MARK: - حالات النخلة

enum PalmMood: String {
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

    var message: String {
        switch self {
        case .small:
            return "كل بداية صغيرة تكبر مع الوقت 🌱"

        case .normal:
            return "نخلتك بخير، كمّلي على هالخطوة!"

        case .growing:
            return "نخلتك تكبر مع كل مبلغ توفّرينه ✨"

        case .blooming:
            return "استمرارك في الادخار خلّى نخلتك تزدهر!"

        case .tired:
            return "نخلتك تحتاج منك شوية اهتمام"

        case .wilted:
            return "اليوم صرفك زاد، وبكرة فرصة جديدة"

        case .annoyed:
            return "خلّينا نرجع للتوازن خطوة بخطوة"
        }
    }

    var showsSparkles: Bool {
        self == .growing || self == .blooming
    }

    var showsLeaves: Bool {
        self == .tired || self == .wilted || self == .annoyed
    }
}

// MARK: - تحديد حالة النخلة

enum PalmRules {

    static func mood(for data: DailyPalmData) -> PalmMood {

        guard data.dailyBudget > 0 else {
            return .normal
        }

        let ratio = max(0, data.spentToday) / data.dailyBudget

        if ratio >= 1.30 {
            return .annoyed
        }

        if ratio > 1.00 {
            return .wilted
        }

        if ratio >= 0.85 {
            return .tired
        }

        if data.savingStreakDays <= 0 &&
            data.savedToday <= 0 {
            return .small
        }

        if data.savedToday > 0 &&
            data.savingStreakDays >= 7 {
            return .blooming
        }

        if data.savedToday > 0 &&
            data.savingStreakDays >= 2 {
            return .growing
        }

        return .normal
    }
}

// MARK: - ألوان التطبيق

private enum PalmColors {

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

// MARK: - صفحة الأهداف والنخلة

struct PalmView: View {

    var data: DailyPalmData = .preview

    @State private var gradientShift = false

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    private var mood: PalmMood {
        PalmRules.mood(for: data)
    }

    private var progress: Double {
        min(1, max(0, data.goalProgress))
    }

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 20) {

                // عنوان الصفحة

                Text("حالة نخلتك اليوم")
                    .font(.system(size: 27, weight: .bold))
                    .foregroundStyle(PalmColors.green)
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )

                // بطاقة النخلة

                VStack(spacing: 8) {

                    AnimatedPalm(mood: mood)
                        .frame(height: 285)

                    Text(mood.message)
                        .font(
                            .system(
                                size: 15,
                                weight: .medium
                            )
                        )
                        .foregroundStyle(PalmColors.green)
                        .multilineTextAlignment(.center)
                        .frame(
                            maxWidth: .infinity,
                            minHeight: 45
                        )
                }
                .padding(16)
                .frame(maxWidth: .infinity)
                .background {
                    RoundedRectangle(cornerRadius: 28)
                        .fill(
                            LinearGradient(
                                colors: [
                                    PalmColors.lime.opacity(0.45),
                                    PalmColors.cream,
                                    PalmColors.lime.opacity(0.15)
                                ],
                                startPoint: gradientShift
                                    ? .topTrailing
                                    : .topLeading,
                                endPoint: gradientShift
                                    ? .bottomLeading
                                    : .bottomTrailing
                            )
                        )
                }

                // بطاقات الصرف والادخار

                HStack(spacing: 12) {

                    statCard(
                        title: "لقد أنفقت اليوم",
                        value: data.spentToday
                    )

                    statCard(
                        title: "لقد وفّرت اليوم",
                        value: data.savedToday
                    )
                }

                // الهدف الادخاري

                VStack(alignment: .leading, spacing: 14) {

                    HStack {

                        Text("الهدف الادخاري")
                            .font(
                                .system(
                                    size: 17,
                                    weight: .bold
                                )
                            )

                        Spacer()

                        Text("\(Int(progress * 100))٪")
                            .font(
                                .system(
                                    size: 21,
                                    weight: .bold
                                )
                            )
                    }

                    GeometryReader { geometry in

                        ZStack(alignment: .leading) {

                            Capsule()
                                .fill(
                                    PalmColors.green.opacity(0.12)
                                )

                            Capsule()
                                .fill(PalmColors.lime)
                                .frame(
                                    width: geometry.size.width * progress
                                )
                        }
                    }
                    .frame(height: 13)

                    Text("كل مبلغ توفّره يقرّبك من هدفك")
                        .font(.system(size: 13))
                        .foregroundStyle(
                            PalmColors.green.opacity(0.75)
                        )
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                }
                .foregroundStyle(PalmColors.green)
                .padding(20)
                .frame(maxWidth: .infinity)
                .background(
                    .white,
                    in: RoundedRectangle(cornerRadius: 22)
                )
            }
            .padding(20)
        }

        // شريط التنقل ثابت أسفل الشاشة
        .safeAreaInset(edge: .bottom, spacing: 0) {
            bottomNavigation
        }

        .environment(
            \.layoutDirection,
            .rightToLeft
        )

        .background(
            PalmColors.cream.ignoresSafeArea()
        )

        .onAppear {

            guard !reduceMotion else {
                return
            }

            withAnimation(
                .easeInOut(duration: 14)
                    .repeatForever(autoreverses: true)
            ) {
                gradientShift = true
            }
        }
    }

    // MARK: - بطاقة المبالغ

    private func statCard(
        title: String,
        value: Double
    ) -> some View {

        VStack(alignment: .leading, spacing: 10) {

            Text(title)
                .font(.system(size: 13))
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )

            Text("\(Int(max(0, value))) ر.س")
                .font(
                    .system(
                        size: 21,
                        weight: .bold
                    )
                )
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
        }
        .foregroundStyle(PalmColors.green)
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(
            .white,
            in: RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - شريط التنقل السفلي

    private var bottomNavigation: some View {

        HStack {

            // الرئيسية - غير محددة
            navigationItem(
                title: "الرئيسية",
                icon: "house",
                selected: false
            )

            Spacer()

            // الأهداف - الصفحة الحالية
            navigationItem(
                title: "الأهداف",
                icon: "target",
                selected: true
            )

            Spacer()

            // السجل - غير محدد
            navigationItem(
                title: "السجل",
                icon: "clock.arrow.circlepath",
                selected: false
            )
        }
        .padding(.horizontal, 35)
        .padding(.top, 14)
        .padding(.bottom, 10)
        .background {
            PalmColors.cream
                .ignoresSafeArea(edges: .bottom)
                .overlay(alignment: .top) {

                    Rectangle()
                        .fill(
                            PalmColors.green.opacity(0.08)
                        )
                        .frame(height: 1)
                }
        }
    }

    private func navigationItem(
        title: String,
        icon: String,
        selected: Bool
    ) -> some View {

        VStack(spacing: 5) {

            Image(systemName: icon)
                .font(.system(size: 22))

            Text(title)
                .font(
                    .system(
                        size: 11,
                        weight: selected ? .bold : .regular
                    )
                )
        }
        .foregroundStyle(
            selected
                ? PalmColors.green
                : PalmColors.green.opacity(0.45)
        )
        .frame(minWidth: 55)
    }
}

// MARK: - النخلة المتحركة

private struct AnimatedPalm: View {

    var mood: PalmMood

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    var body: some View {

        TimelineView(
            .animation(
                minimumInterval: 1.0 / 24.0,
                paused: reduceMotion
            )
        ) { timeline in

            let time = reduceMotion
                ? 0
                : timeline.date.timeIntervalSinceReferenceDate

            let sway = sin(time * 0.85) * 1.5

            ZStack {

                // تكبير النخلة نفسها دون تكبير الفريم

                Image(mood.imageName)
                    .resizable()
                    .scaledToFit()
                    .scaleEffect(1.45)
                    .rotationEffect(
                        .degrees(sway),
                        anchor: .bottom
                    )
                    .scaleEffect(
                        1 + sin(time * 1.3) * 0.008
                    )

                // نجوم عند الادخار

                if mood.showsSparkles {

                    sparkle(
                        "sparkle_01",
                        x: -105,
                        y: -68,
                        time: time,
                        phase: 0
                    )

                    sparkle(
                        "sparkle_02",
                        x: 105,
                        y: -92,
                        time: time,
                        phase: 1.7
                    )
                }

                // أوراق متساقطة عند زيادة الصرف

                if mood.showsLeaves {

                    fallingLeaf(
                        "leaf_01",
                        x: -105,
                        time: time,
                        phase: 0
                    )

                    fallingLeaf(
                        "leaf_02",
                        x: 95,
                        time: time,
                        phase: 1.5
                    )
                }
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
        }
    }

    // MARK: - النجوم

    private func sparkle(
        _ name: String,
        x: CGFloat,
        y: CGFloat,
        time: Double,
        phase: Double
    ) -> some View {

        Image(name)
            .resizable()
            .scaledToFit()
            .frame(width: 38, height: 38)
            .opacity(
                0.55 + 0.35 *
                (0.5 + 0.5 * sin(time * 1.8 + phase))
            )
            .scaleEffect(
                0.85 + 0.15 * sin(time * 1.8 + phase)
            )
            .offset(x: x, y: y)
    }

    // MARK: - الأوراق المتساقطة

    private func fallingLeaf(
        _ name: String,
        x: CGFloat,
        time: Double,
        phase: Double
    ) -> some View {

        let cycle = (
            time * 0.30 + phase
        ).truncatingRemainder(dividingBy: 1)

        return Image(name)
            .resizable()
            .scaledToFit()
            .frame(width: 36, height: 36)
            .rotationEffect(
                .degrees(cycle * 110)
            )
            .opacity(1 - cycle)
            .offset(
                x: x + sin(time * 2 + phase) * 14,
                y: -65 + cycle * 205
            )
    }
}

// MARK: - المعاينة

#Preview {
    PalmView(data: .preview)
}

