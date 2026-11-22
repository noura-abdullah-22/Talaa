
import SwiftUI
import SwiftData

// MARK: - Brand Colors

private enum TalStyle {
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

    static let background = Color(
        red: 248.0 / 255,
        green: 250.0 / 255,
        blue: 247.0 / 255
    )

    static let red = Color(
        red: 177.0 / 255,
        green: 65.0 / 255,
        blue: 65.0 / 255
    )
}

// MARK: - Arabic Numbers

private enum TalDigits {

    static func display(_ value: Double) -> String {
        let formatted = value.formatted(
            .number
                .locale(Locale(identifier: "en_US"))
                .precision(.fractionLength(0...2))
        )
        return toArabic(formatted)
    }

    static func toArabic(_ text: String) -> String {
        let english = Array("0123456789")
        let arabic = Array("٠١٢٣٤٥٦٧٨٩")
        var result = text

        for index in 0..<10 {
            result = result.replacingOccurrences(
                of: String(english[index]),
                with: String(arabic[index])
            )
        }
        return result
    }

    static func parse(_ text: String) -> Double? {
        let arabic = Array("٠١٢٣٤٥٦٧٨٩")
        let persian = Array("۰۱۲۳۴۵۶۷۸۹")
        let english = Array("0123456789")
        var result = text

        for index in 0..<10 {
            result = result
                .replacingOccurrences(
                    of: String(arabic[index]),
                    with: String(english[index])
                )
                .replacingOccurrences(
                    of: String(persian[index]),
                    with: String(english[index])
                )
        }

        result = result
            .replacingOccurrences(of: "٫", with: ".")
            .replacingOccurrences(of: "٬", with: "")
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "﷼", with: "")
            .replacingOccurrences(of: "ر.س", with: "")

        return Double(result)
    }
}

// MARK: - Palm States

private enum TalMood: String, CaseIterable {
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
        case .small: return "نخلة صغيرة"
        case .normal: return "نخلة طبيعية"
        case .growing: return "نخلة تنمو"
        case .blooming: return "نخلة مزدهرة"
        case .tired: return "نخلة متعبة"
        case .wilted: return "نخلة ذابلة"
        case .annoyed: return "نخلة منزعجة"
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

// MARK: - Goals Screen

struct PalmView: View {

    @AppStorage(BudgetKeys.goalAmount)
    private var goalAmount = 2000.0

    @AppStorage(BudgetKeys.dailyBudget)
    private var dailyBudgetText = ""

    @AppStorage(BudgetKeys.incomeDay)
    private var incomeDay = 0

    @Query private var expenses: [Expense]

    // حالة يختارها المحاكي للمعاينة فقط (الضغطة الطويلة). nil = الحالة الحقيقية
    @State private var previewMood: TalMood?
    @State private var showSimulator = false
    @State private var showGoalEditor = false

    private var dailyBudget: Double { Fmt.parse(dailyBudgetText) ?? 0 }

    // مجموع المصاريف داخل مدة معيّنة
    private func spent(in interval: DateInterval) -> Double {
        expenses
            .filter { interval.contains($0.date) }
            .reduce(0) { $0 + $1.amount }
    }

    private var spentToday: Double {
        guard let today = Calendar.current.dateInterval(of: .day, for: .now) else { return 0 }
        return spent(in: today)
    }

    // اللي باقي من ميزانية اليوم
    private var savedToday: Double { max(dailyBudget - spentToday, 0) }

    // التوفير من بداية الشهر المالي (من يوم الدخل)
    // = (الميزانية اليومية × الأيام اللي مرت) - مصاريف الشهر
    private var savedThisMonth: Double {
        let month = BudgetPeriod.currentMonth(incomeDay: incomeDay)
        let days = BudgetPeriod.daysElapsed(incomeDay: incomeDay)
        return max(dailyBudget * Double(days) - spent(in: month), 0)
    }

    private var progress: Double {
        guard goalAmount > 0 else { return 0 }
        return min(max(savedThisMonth / goalAmount, 0), 1)
    }

    // حالة النخلة الحقيقية حسب مصاريف اليوم والتقدم نحو الهدف
    private var actualMood: TalMood {
        guard dailyBudget > 0 else { return .small }   // ما فيه ميزانية لسه

        let ratio = spentToday / dailyBudget
        switch ratio {
        case 1.5...:   return .wilted    // صرف أكثر من مرة ونص الميزانية
        case 1.0...:   return .annoyed   // تعدّى الميزانية
        case 0.8...:   return .tired     // قرّب يخلص الميزانية
        default:
            if progress >= 0.75 { return .blooming }
            if progress >= 0.3 { return .growing }
            return .normal
        }
    }

    private var mood: TalMood { previewMood ?? actualMood }

    // المحاكي يكتب في previewMood
    private var moodBinding: Binding<TalMood> {
        Binding(get: { mood }, set: { previewMood = $0 })
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                TalCornerGradient()
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {

                        Text("حالة نخلتك اليوم")
                            .font(.system(size: 25, weight: .bold))
                            .foregroundStyle(TalStyle.green)
                            .frame(
                                maxWidth: .infinity,
                                alignment: .leading
                            )
                            .padding(.top, 18)

                        // Large Animated Palm
                        TalAnimatedPalm(
                            imageName: mood.imageName,
                            showSparkles:
                                mood == .growing ||
                                mood == .blooming
                        )
                        .frame(
                            width: geometry.size.width - 32,
                            height: 310
                        )
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                        .onLongPressGesture(minimumDuration: 0.5) {
                            showSimulator = true
                        }

                        // Encouraging Message
                        Text(mood.message)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(TalStyle.green)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.top, -8)
                            .padding(.bottom, 12)

                        // Money Cards
                        HStack(spacing: 12) {
                            amountCard(
                                title: "لقد وفّرت :",
                                amount: savedToday,
                                amountColor: TalStyle.green
                            )

                            amountCard(
                                title: "لقد أنفقت :",
                                amount: spentToday,
                                amountColor: TalStyle.red
                            )
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 35)

                        // Goal Card
                        goalCard
                            .padding(.top, 18)

                        Spacer(minLength: 20)
                    }
                    .padding(.horizontal, 16)
                    .frame(
                        minHeight: geometry.size.height,
                        alignment: .top
                    )
                }
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
        // لما نرجع للشاشة نرجع للحالة الحقيقية
        .onDisappear { previewMood = nil }
        .sheet(isPresented: $showSimulator) {
            TalMoodPicker(selectedMood: moodBinding)
                .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showGoalEditor) {
            TalGoalEditor(goalAmount: $goalAmount)
                .presentationDetents([.medium])
        }
    }

    // MARK: - Money Cards

    private func amountCard(
        title: String,
        amount: Double,
        amountColor: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(TalStyle.green)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            TalMoney(
                amount: amount,
                color: amountColor,
                fontSize: 21
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(15)
        .background {
            RoundedRectangle(cornerRadius: 16)
                .fill(.white.opacity(0.93))
        }
    }

    // MARK: - Goal Card

    private var goalCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("الهدف :")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(TalStyle.green)

                Spacer()

                Button {
                    showGoalEditor = true
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 17))
                        .foregroundStyle(TalStyle.green)
                        .frame(width: 36, height: 36)
                }
                .buttonStyle(.plain)
            }

            TalMoney(
                amount: goalAmount,
                color: TalStyle.green,
                fontSize: 28
            )

            GeometryReader { bar in
                ZStack(alignment: .trailing) {
                    Capsule()
                        .fill(TalStyle.green.opacity(0.13))

                    Capsule()
                        .fill(TalStyle.lime)
                        .frame(width: bar.size.width * progress)
                }
                .environment(\.layoutDirection, .leftToRight)
            }
            .frame(height: 12)
            .animation(.easeInOut(duration: 0.4), value: progress)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 18)
                .fill(.white.opacity(0.95))
        }
    }
}

// MARK: - Animated Gradient

private struct TalCornerGradient: View {

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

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
                    TalStyle.background

                    glow(
                        color: TalStyle.lime.opacity(0.90),
                        size: geo.size.width * 1.25
                    )
                    .position(
                        x: geo.size.width + sin(t * 0.75) * 65,
                        y: 25 + cos(t * 0.65) * 55
                    )

                    glow(
                        color: TalStyle.green.opacity(0.22),
                        size: geo.size.width * 1.15
                    )
                    .position(
                        x: sin(t * 0.6) * 60,
                        y: 90 + cos(t * 0.7) * 60
                    )

                    glow(
                        color: TalStyle.lime.opacity(0.75),
                        size: geo.size.width * 1.35
                    )
                    .position(
                        x: 20 + cos(t * 0.7) * 70,
                        y: geo.size.height - 20 + sin(t * 0.65) * 60
                    )
                }
                .frame(
                    width: geo.size.width,
                    height: geo.size.height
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
            .frame(width: size, height: size)
    }
}

// MARK: - Palm Animation

private struct TalAnimatedPalm: View {

    let imageName: String
    let showSparkles: Bool

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    var body: some View {
        TimelineView(
            .animation(
                minimumInterval: 1.0 / 30.0,
                paused: reduceMotion
            )
        ) { timeline in

            let t = reduceMotion
                ? 0.0
                : timeline.date.timeIntervalSinceReferenceDate

            ZStack {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .scaleEffect(2.0)
                    .rotationEffect(
                        .degrees(sin(t * 1.2) * 2.2),
                        anchor: .bottom
                    )
                    .offset(y: sin(t * 1.6) * 5)

                if showSparkles {
                    Image("sparkle_01")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 38, height: 38)
                        .offset(
                            x: -105,
                            y: -95 + sin(t * 2) * 8
                        )

                    Image("sparkle_02")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 30, height: 30)
                        .offset(
                            x: 110,
                            y: -60 + cos(t * 2) * 8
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

// MARK: - Riyal Symbol (Left of Amount)

private struct TalMoney: View {

    let amount: Double
    let color: Color
    let fontSize: CGFloat

    var body: some View {
        HStack(spacing: 5) {
            Text(TalDigits.display(amount))
                .font(.system(size: fontSize, weight: .bold))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            Image("SaudiRiyal")
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .foregroundStyle(color)
                .frame(
                    width: fontSize * 0.9,
                    height: fontSize * 0.9
                )
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}

// MARK: - Goal Editor (Right-Aligned Input)

private struct TalGoalEditor: View {

    @Binding var goalAmount: Double

    @Environment(\.dismiss)
    private var dismiss

    @State private var amountText = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {

                HStack {
                    Text("المبلغ المستهدف")
                        .font(.system(size: 15))
                        .foregroundStyle(TalStyle.green)

                    Spacer()
                }

                // Input starts from the RIGHT
                HStack(spacing: 8) {

                    TextField(
                        "اكتب مبلغ الهدف",
                        text: $amountText
                    )
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .environment(\.layoutDirection, .leftToRight)
                    .frame(maxWidth: .infinity)

                    Image("SaudiRiyal")
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .foregroundStyle(TalStyle.green)
                        .frame(width: 20, height: 20)
                }
                .environment(\.layoutDirection, .rightToLeft)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(.white)
                )

                Spacer()
            }
            .padding(20)
            .background(
                TalStyle.background.ignoresSafeArea()
            )
            .navigationTitle("تعديل الهدف")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("حفظ") {
                        guard let value = TalDigits.parse(amountText),
                              value > 0,
                              value.isFinite else {
                            return
                        }

                        goalAmount = value
                        dismiss()
                    }
                    .foregroundStyle(TalStyle.green)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("إلغاء") {
                        dismiss()
                    }
                    .foregroundStyle(TalStyle.green)
                }
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
        .onAppear {
            amountText = TalDigits.display(goalAmount)
        }
    }
}

// MARK: - Palm Simulator

private struct TalMoodPicker: View {

    @Binding var selectedMood: TalMood

    @Environment(\.dismiss)
    private var dismiss

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(
                    columns: columns,
                    spacing: 14
                ) {
                    ForEach(TalMood.allCases, id: \.self) { mood in
                        Button {
                            selectedMood = mood
                            dismiss()
                        } label: {
                            VStack(spacing: 8) {
                                Image(mood.imageName)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 110)

                                Text(mood.title)
                                    .font(.system(
                                        size: 13,
                                        weight: .medium
                                    ))
                                    .foregroundStyle(TalStyle.green)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(
                                        selectedMood == mood
                                            ? TalStyle.lime.opacity(0.35)
                                            : .white
                                    )
                            }
                            .overlay {
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(
                                        selectedMood == mood
                                            ? TalStyle.green
                                            : .clear,
                                        lineWidth: 1.5
                                    )
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(18)
            }
            .background(
                TalStyle.background.ignoresSafeArea()
            )
            .navigationTitle("محاكي حالات النخلة")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("إغلاق") {
                        dismiss()
                    }
                    .foregroundStyle(TalStyle.green)
                }
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}

#Preview {
    PalmView()
        .modelContainer(for: Expense.self, inMemory: true)
        .safeAreaInset(edge: .bottom) { AppTabBar(selected: .constant(1)) }
        .environment(\.layoutDirection, .rightToLeft)
}
