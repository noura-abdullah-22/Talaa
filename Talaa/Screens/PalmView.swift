import SwiftUI

// MARK: - Colors

private enum GoalColors {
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

    static let red = Color(
        red: 177.0 / 255,
        green: 65.0 / 255,
        blue: 65.0 / 255
    )

    static let softGreen = Color(
        red: 144.0 / 255,
        green: 196.0 / 255,
        blue: 134.0 / 255
    )
}

// MARK: - Arabic Number Helpers

private enum GoalNumbers {

    static func display(_ value: Double) -> String {
        let formatted = value.formatted(
            .number.precision(.fractionLength(0...2))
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

private enum GoalPalmMood: String, CaseIterable {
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
}

// MARK: - Riyal Amount
// Number on right, riyal symbol on left

private struct GoalAmount: View {
    let amount: Double
    var color: Color = GoalColors.green
    var size: CGFloat = 16

    var body: some View {
        HStack(spacing: 5) {
            Text(GoalNumbers.display(amount))
                .font(.system(size: size, weight: .bold))

            Image("riyal_symbol")
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
        }
        .foregroundStyle(color)
        .environment(\.layoutDirection, .rightToLeft)
    }
}

// MARK: - Full Page Gradient


private struct GoalsGradient: View {

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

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

                let wave = sin(time * 0.65)
                let wave2 = cos(time * 0.52)

                ZStack {
                    // خلفية فاتحة جدًا
                    Color(
                        red: 255.0 / 255,
                        green: 253.0 / 255,
                        blue: 247.0 / 255
                    )

                    // إضاءة ليمونية متحركة بالأعلى
                    Ellipse()
                        .fill(
                            GoalColors.lime.opacity(0.17)
                        )
                        .frame(
                            width: geo.size.width * 1.5,
                            height: geo.size.height * 0.65
                        )
                        .blur(radius: 85)
                        .offset(
                            x: wave * 85,
                            y: -geo.size.height * 0.30
                                + wave2 * 35
                        )

                    // إضاءة خضراء ناعمة بالمنتصف
                    Ellipse()
                        .fill(
                            GoalColors.softGreen.opacity(0.13)
                        )
                        .frame(
                            width: geo.size.width * 1.4,
                            height: geo.size.height * 0.6
                        )
                        .blur(radius: 90)
                        .offset(
                            x: wave2 * 100,
                            y: geo.size.height * 0.12
                                + wave * 45
                        )

                    // إضاءة ليمونية أسفل الصفحة
                    Ellipse()
                        .fill(
                            GoalColors.lime.opacity(0.12)
                        )
                        .frame(
                            width: geo.size.width * 1.3,
                            height: geo.size.height * 0.55
                        )
                        .blur(radius: 90)
                        .offset(
                            x: -wave * 90,
                            y: geo.size.height * 0.40
                                - wave2 * 30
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
        .allowsHitTesting(false)
    }
}

// MARK: - Goals Screen

struct PalmView: View {

    @AppStorage("tal_goal_amount")
    private var goalAmount = 2000.0

    // Temporary demo amounts
    @State private var spentToday = 200.0
    @State private var savedToday = 360.0

    @State private var selectedMood: GoalPalmMood = .normal
    @State private var showEditGoal = false

    // Automatically calculated progress
    private var goalProgress: Double {
        guard goalAmount > 0 else { return 0 }

        return min(
            max(savedToday / goalAmount, 0),
            1
        )
    }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 0) {

                    // Title
                    HStack {
                        Text("حالة نخلتك اليوم")
                            .font(
                                .system(
                                    size: 21,
                                    weight: .bold
                                )
                            )
                            .foregroundStyle(.black)

                        Spacer()
                    }
                    .padding(.top, 32)

                    // Original animated palm
                    GoalAnimatedPalm(mood: selectedMood)
                        .frame(maxWidth: .infinity)
                        .frame(height: 335)
                        .padding(.top, 32)
                        .padding(.bottom, 22)
                        .onLongPressGesture {
                            // Temporary demo for teacher
                            let moods = GoalPalmMood.allCases

                            guard let index = moods.firstIndex(
                                of: selectedMood
                            ) else { return }

                            selectedMood = moods[
                                (index + 1) % moods.count
                            ]
                        }

                    // Spending and saving
                    HStack(spacing: 16) {
                        moneyCard(
                            title: "لقد وفّرت :",
                            amount: savedToday,
                            color: GoalColors.green,
                            background: Color(
                                red: 0.93,
                                green: 0.97,
                                blue: 0.92
                            )
                        )

                        moneyCard(
                            title: "لقد أنفقت :",
                            amount: spentToday,
                            color: GoalColors.red,
                            background: Color(
                                red: 1,
                                green: 0.955,
                                blue: 0.95
                            )
                        )
                    }
                    .padding(.top, 8)

                    // Goal card
                    VStack(spacing: 12) {

                        HStack(spacing: 6) {
                            Text("الهدف :")
                                .font(
                                    .system(
                                        size: 15,
                                        weight: .bold
                                    )
                                )

                            GoalAmount(
                                amount: goalAmount,
                                size: 15
                            )

                            Spacer()

                            Button {
                                showEditGoal = true
                            } label: {
                                Image(systemName: "pencil")
                                    .font(
                                        .system(
                                            size: 17,
                                            weight: .semibold
                                        )
                                    )
                                    .foregroundStyle(
                                        GoalColors.green
                                    )
                                    .frame(
                                        width: 34,
                                        height: 34
                                    )
                            }
                            .accessibilityLabel("تعديل الهدف")
                        }
                        .foregroundStyle(GoalColors.green)

                        // Right-to-left progress bar
                        GeometryReader { bar in
                            ZStack(alignment: .trailing) {
                                Capsule()
                                    .fill(
                                        GoalColors.green
                                            .opacity(0.16)
                                    )

                                Capsule()
                                    .fill(GoalColors.lime)
                                    .frame(
                                        width: bar.size.width
                                            * goalProgress
                                    )
                            }
                            .environment(
                                \.layoutDirection,
                                .leftToRight
                            )
                        }
                        .frame(height: 12)
                        .animation(
                            .easeInOut(duration: 0.45),
                            value: goalProgress
                        )
                    }
                    .padding(.horizontal, 17)
                    .padding(.vertical, 13)
                    .background(.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 13)
                    )
                    .padding(.top, 38)

                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 30)
                .frame(
                    maxWidth: .infinity,
                    minHeight: geo.size.height,
                    alignment: .top
                )
            }
            .scrollIndicators(.hidden)
        }
        .background {
            GoalsGradient()
                .ignoresSafeArea(edges: .all)
        }
        .environment(
            \.layoutDirection,
            .rightToLeft
        )
        .sheet(isPresented: $showEditGoal) {
            GoalEditSheet(goalAmount: $goalAmount)
                .presentationDetents([.medium])
        }
    }

    private func moneyCard(
        title: String,
        amount: Double,
        color: Color,
        background: Color
    ) -> some View {
        VStack(spacing: 7) {
            Text(title)
                .font(
                    .system(
                        size: 14,
                        weight: .bold
                    )
                )
                .foregroundStyle(color)

            GoalAmount(
                amount: amount,
                color: color,
                size: 15
            )
        }
        .frame(maxWidth: .infinity)
        .frame(height: 70)
        .background(background)
        .clipShape(
            RoundedRectangle(cornerRadius: 11)
        )
    }
}

// MARK: - Edit Goal

private struct GoalEditSheet: View {
    @Binding var goalAmount: Double

    @Environment(\.dismiss)
    private var dismiss

    @State private var amountText = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("المبلغ المستهدف") {
                    HStack {
                        TextField(
                            "اكتبي مبلغ الهدف",
                            text: $amountText
                        )
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        Image("riyal_symbol")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                    }
                }
            }
            .navigationTitle("تعديل الهدف")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(
                    placement: .cancellationAction
                ) {
                    Button("إلغاء") {
                        dismiss()
                    }
                }

                ToolbarItem(
                    placement: .confirmationAction
                ) {
                    Button("حفظ") {
                        if let amount = GoalNumbers.parse(amountText),
                           amount > 0,
                           amount.isFinite {
                            goalAmount = amount
                            dismiss()
                        }
                    }
                }
            }
            .onAppear {
                amountText = GoalNumbers.display(goalAmount)
            }
        }
        .environment(
            \.layoutDirection,
            .rightToLeft
        )
    }
}

// MARK: - Palm Animation (No Blinking)

private struct GoalAnimatedPalm: View {
    let mood: GoalPalmMood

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

            let slow =
                mood == .tired ||
                mood == .wilted

            let sway = sin(
                t * (slow ? 0.45 : 0.85)
            ) * (slow ? 0.7 : 1.5)

            let breathe = 1.0
                + sin(t * 1.25) * 0.009

            let bob = sin(t * 1.1) * 2.5

            ZStack {
                Image(mood.imageName)
                    .resizable()
                    .scaledToFit()
                    .scaleEffect(1.24)
                    .scaleEffect(
                        breathe,
                        anchor: .bottom
                    )
                    .rotationEffect(
                        .degrees(sway),
                        anchor: .bottom
                    )
                    .offset(y: bob)

                if !reduceMotion &&
                    (mood == .growing ||
                     mood == .blooming) {

                    sparkle(
                        "sparkle_01",
                        x: -105,
                        y: -85,
                        time: t
                    )

                    sparkle(
                        "sparkle_02",
                        x: 105,
                        y: -105,
                        time: t + 1.2
                    )
                }
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
        }
    }

    private func sparkle(
        _ name: String,
        x: CGFloat,
        y: CGFloat,
        time: Double
    ) -> some View {
        Image(name)
            .resizable()
            .scaledToFit()
            .frame(width: 34, height: 34)
            .opacity(
                0.3 + 0.7 * abs(sin(time * 1.5))
            )
            .offset(x: x, y: y)
    }
}

#Preview {
    PalmView()
}


    PalmView()
}

