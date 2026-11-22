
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

        // الفواصل العربية: "٬" للآلاف و "٫" للكسور
        return toArabic(formatted)
            .replacingOccurrences(of: ",", with: "٬")
            .replacingOccurrences(of: ".", with: "٫")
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

// MARK: - Five Palm States

private enum TalMood: String {
    case small
    case normal
    case blooming
    case tired
    case annoyed

    var imageName: String {
        "palm_\(rawValue)"
    }

    var title: String {
        switch self {
        case .small:
            return "نخلة صغيرة"
        case .normal:
            return "نخلة طبيعية"
        case .blooming:
            return "نخلة مزدهرة"
        case .tired:
            return "نخلة متعبة"
        case .annoyed:
            return "نخلة منزعجة"
        }
    }

    var message: String {
        switch self {
        case .small:
            return "كل بداية صغيرة وراها نمو كبير 🌱"

        case .normal:
            return "نخلتك بخير وتنمو مع تقدمك، استمر"

        case .blooming:
            return "يا سلام! نخلتك تزدهر مع تقدمك"

        case .tired:
            return "نخلتك تحتاج شوية اهتمام، وبكرة فرصة جديدة"

        case .annoyed:
            return "خلّنا نرجع للتوازن بهدوء"
        }
    }
}

// MARK: - Palm State Calculation

private enum TalMoodCalculator {

    static func calculate(
        saved: Double,
        spent: Double,
        goal: Double
    ) -> TalMood {

        let safeSaved = max(0, saved)
        let safeSpent = max(0, spent)

        if safeSaved == 0 && safeSpent == 0 {
            return .small
        }

        let total = safeSaved + safeSpent

        guard total > 0 else {
            return .small
        }

        let savingsRate = safeSaved / total

        let goalProgress: Double = goal > 0
            ? safeSaved / goal
            : 0

        if goalProgress >= 1 || savingsRate >= 0.70 {
            return .blooming
        }

        if savingsRate >= 0.40 {
            return .normal
        }

        if savingsRate >= 0.15 {
            return .tired
        }

        return .annoyed
    }
}

// MARK: - Palm Animation Settings

private struct TalPalmMotion {

    let swayDegrees: Double
    let swaySpeed: Double
    let floatDistance: Double
    let floatSpeed: Double
    let scalePulse: Double
    let pulseSpeed: Double

    static func settings(for mood: TalMood) -> TalPalmMotion {
        switch mood {

        case .small:
            // Gentle, shy movement.
            return TalPalmMotion(
                swayDegrees: 1.5,
                swaySpeed: 1.0,
                floatDistance: 3,
                floatSpeed: 1.3,
                scalePulse: 0.006,
                pulseSpeed: 1.2
            )

        case .normal:
            // Calm and healthy.
            return TalPalmMotion(
                swayDegrees: 2.2,
                swaySpeed: 1.2,
                floatDistance: 5,
                floatSpeed: 1.6,
                scalePulse: 0.008,
                pulseSpeed: 1.4
            )

        case .blooming:
            // More lively and energetic.
            return TalPalmMotion(
                swayDegrees: 3.0,
                swaySpeed: 1.5,
                floatDistance: 7,
                floatSpeed: 1.8,
                scalePulse: 0.012,
                pulseSpeed: 1.7
            )

        case .tired:
            // Slow, subtle movement.
            return TalPalmMotion(
                swayDegrees: 0.9,
                swaySpeed: 0.55,
                floatDistance: 2,
                floatSpeed: 0.7,
                scalePulse: 0.004,
                pulseSpeed: 0.65
            )

        case .annoyed:
            // Slightly restless movement.
            return TalPalmMotion(
                swayDegrees: 1.4,
                swaySpeed: 2.2,
                floatDistance: 2,
                floatSpeed: 2.0,
                scalePulse: 0.005,
                pulseSpeed: 2.0
            )
        }
    }
}

// MARK: - Animated Palm

private struct TalAnimatedPalm: View {

    let mood: TalMood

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

            let motion = TalPalmMotion.settings(for: mood)

            let rotation = sin(
                time * motion.swaySpeed
            ) * motion.swayDegrees

            let verticalOffset = sin(
                time * motion.floatSpeed
            ) * motion.floatDistance

            let scale = 2.0 * (
                1.0
                + sin(time * motion.pulseSpeed)
                * motion.scalePulse
            )

            ZStack {
                Image(mood.imageName)
                    .resizable()
                    .scaledToFit()
                    .scaleEffect(scale)
                    .rotationEffect(
                        .degrees(rotation),
                        anchor: .bottom
                    )
                    .offset(y: verticalOffset)

                // Sparkles for blooming only.
                if mood == .blooming {
                    Image("sparkle_01")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 38, height: 38)
                        .offset(
                            x: -105,
                            y: -95 + sin(time * 2) * 8
                        )

                    Image("sparkle_02")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 30, height: 30)
                        .offset(
                            x: 110,
                            y: -60 + cos(time * 2) * 8
                        )
                }
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
        }
        .accessibilityLabel(mood.title)
    }
}

// MARK: - Palm Screen

struct PalmView: View {

    @AppStorage(BudgetKeys.goalAmount)
    private var goalAmount = 2000.0

    @AppStorage(BudgetKeys.dailyBudget)
    private var dailyBudgetText = ""

    @AppStorage(BudgetKeys.incomeDay)
    private var incomeDay = 0

    // المصاريف الحقيقية (من الـ Shortcut والمدفوعات الإضافية)
    @Query private var expenses: [Expense]

    @Environment(\.modelContext) private var modelContext

    @State private var showGoalEditor = false
    @State private var editingExpense: Expense?

    private var dailyBudget: Double { Fmt.parse(dailyBudgetText) ?? 0 }

    // خصومات الشهر المالي الحالي (الأحدث أولاً)
    private var monthExpenses: [Expense] {
        let month = BudgetPeriod.currentMonth(incomeDay: incomeDay)
        return expenses
            .filter { month.contains($0.date) }
            .sorted { $0.date > $1.date }
    }

    // مجموع مصاريف الشهر المالي
    private var spentThisMonth: Double {
        monthExpenses.reduce(0) { $0 + $1.amount }
    }

    // مبلغ التوفير الإجمالي من بداية الشهر المالي (من يوم الدخل)
    // = (الميزانية اليومية × الأيام اللي مرت) - كل الخصومات
    // أي مصروف جديد ينخصم منه مباشرة
    private var savedThisMonth: Double {
        let days = BudgetPeriod.daysElapsed(incomeDay: incomeDay)
        return max(dailyBudget * Double(days) - spentThisMonth, 0)
    }

    // حالة النخلة بحاسبة لمى، بالأرقام الحقيقية
    private var mood: TalMood {
        TalMoodCalculator.calculate(
            saved: savedThisMonth,
            spent: spentThisMonth,
            goal: goalAmount
        )
    }

    private var progress: Double {
        guard goalAmount > 0 else { return 0 }
        return min(max(savedThisMonth / goalAmount, 0), 1)
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {

                    Text("حالة نخلتك اليوم")
                        .font(.system(
                            size: 25,
                            weight: .bold
                        ))
                        .foregroundStyle(TalStyle.green)
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                        .padding(.top, 18)

                    // Animated palm with its own motion.
                    TalAnimatedPalm(mood: mood)
                        .frame(
                            width: geometry.size.width - 32,
                            height: 310
                        )
                        .frame(maxWidth: .infinity)

                    Text(mood.message)
                        .font(.system(
                            size: 16,
                            weight: .semibold
                        ))
                        .foregroundStyle(TalStyle.green)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.top, -8)
                        .padding(.bottom, 12)

                    HStack(spacing: 12) {
                        amountCard(
                            title: "لقد وفّرت :",
                            amount: savedThisMonth,
                            amountColor: TalStyle.green
                        )

                        amountCard(
                            title: "لقد أنفقت :",
                            amount: spentThisMonth,
                            amountColor: TalStyle.red
                        )
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 35)

                    goalCard
                        .padding(.top, 18)

                    deductionsCard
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
        .background(AppGradientBackground())
        .environment(
            \.layoutDirection,
            .rightToLeft
        )
        .sheet(isPresented: $showGoalEditor) {
            TalGoalEditor(goalAmount: $goalAmount)
                .presentationDetents([.medium])
        }
        // نافذة تعديل الخصم (نفس نافذة السجل)
        .blur(radius: editingExpense != nil ? 10 : 0)
        .overlay {
            if let expense = editingExpense {
                ZStack {
                    Color.white.opacity(0.25)
                        .ignoresSafeArea()
                        .onTapGesture { editingExpense = nil }

                    AddPaymentView(editing: expense) { editingExpense = nil }
                        .id(expense.persistentModelID)
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: editingExpense != nil)
    }

    // MARK: - Deductions Card

    // كل مصروف ينضاف هنا كخصم، والضغطة المطوّلة تعدّل أو تحذف
    private var deductionsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("الخصومات :")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(TalStyle.green)

            if monthExpenses.isEmpty {
                Text("ما فيه خصومات هالشهر 🌴")
                    .font(.system(size: 14))
                    .foregroundStyle(TalStyle.green.opacity(0.6))
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 8)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(monthExpenses.enumerated()), id: \.element.persistentModelID) { index, expense in
                        deductionRow(expense)
                            .contentShape(Rectangle())
                            .contextMenu {
                                Button {
                                    editingExpense = expense
                                } label: {
                                    Label("تعديل", systemImage: "pencil")
                                }
                                Button(role: .destructive) {
                                    modelContext.delete(expense)
                                    try? modelContext.save()
                                } label: {
                                    Label("حذف", systemImage: "trash")
                                }
                            }

                        if index < monthExpenses.count - 1 {
                            Divider()
                        }
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 18)
                .fill(.white.opacity(0.95))
        }
    }

    private func deductionRow(_ expense: Expense) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.merchant)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(TalStyle.green)
                    .lineLimit(1)

                Text(Fmt.dayMonth(expense.date) + " • " + Fmt.time(expense.date))
                    .font(.system(size: 12))
                    .foregroundStyle(Color.appSecondaryText)
            }

            Spacer()

            HStack(spacing: 2) {
                Text("-")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(TalStyle.red)
                TalMoney(amount: expense.amount, color: TalStyle.red, fontSize: 17)
            }
        }
        .padding(.vertical, 10)
    }

    // MARK: - Money Cards

    private func amountCard(
        title: String,
        amount: Double,
        amountColor: Color
    ) -> some View {

        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(
                    size: 15,
                    weight: .medium
                ))
                .foregroundStyle(TalStyle.green)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            TalMoney(
                amount: amount,
                color: amountColor,
                fontSize: 21
            )
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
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
                    .font(.system(
                        size: 18,
                        weight: .semibold
                    ))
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
                        .fill(
                            TalStyle.green.opacity(0.13)
                        )

                    Capsule()
                        .fill(TalStyle.lime)
                        .frame(
                            width: bar.size.width * progress
                        )
                }
                .environment(
                    \.layoutDirection,
                    .leftToRight
                )
            }
            .frame(height: 12)
        }
        .padding(20)
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .background {
            RoundedRectangle(cornerRadius: 18)
                .fill(.white.opacity(0.95))
        }
    }
}

// MARK: - Riyal Symbol

private struct TalMoney: View {

    let amount: Double
    let color: Color
    let fontSize: CGFloat

    var body: some View {
        HStack(spacing: 5) {
            Text(TalDigits.display(amount))
                .font(.system(
                    size: fontSize,
                    weight: .bold
                ))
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
        .environment(
            \.layoutDirection,
            .rightToLeft
        )
    }
}

// MARK: - Goal Editor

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

                HStack(spacing: 8) {

                    TextField(
                        "اكتب مبلغ الهدف",
                        text: $amountText
                    )
                    .keyboardType(.decimalPad)
                    .arabicDigits($amountText)
                    .multilineTextAlignment(.trailing)
                    .environment(
                        \.layoutDirection,
                        .leftToRight
                    )
                    .frame(maxWidth: .infinity)

                    Image("SaudiRiyal")
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .foregroundStyle(TalStyle.green)
                        .frame(width: 20, height: 20)
                }
                .environment(
                    \.layoutDirection,
                    .rightToLeft
                )
                .padding(14)
                .background {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(.white)
                }

                Spacer()
            }
            .padding(20)
            .background(
                TalStyle.background.ignoresSafeArea()
            )
            .navigationTitle("تعديل الهدف")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                // Arabic RTL: Cancel on the right.
                ToolbarItem(placement: .topBarLeading) {
                    Button("إلغاء") {
                        dismiss()
                    }
                    .foregroundStyle(TalStyle.green)
                }

                // Save on the left.
                ToolbarItem(placement: .topBarTrailing) {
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
            }
        }
        .environment(
            \.layoutDirection,
            .rightToLeft
        )
        .onAppear {
            amountText = TalDigits.display(goalAmount)
        }
    }
}

#Preview {
    PalmView()
        .modelContainer(for: Expense.self, inMemory: true)
        .safeAreaInset(edge: .bottom) {
            AppTabBar(selected: .constant(1))
        }
        .environment(
            \.layoutDirection,
            .rightToLeft
        )
}

