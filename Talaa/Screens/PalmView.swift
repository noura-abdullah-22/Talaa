import SwiftUI

private enum GoalColors {
    static let green = Color(red: 21.0/255, green: 67.0/255, blue: 38.0/255)
    static let lime = Color(red: 211.0/255, green: 249.0/255, blue: 84.0/255)
    static let cream = Color(red: 248.0/255, green: 250.0/255, blue: 247.0/255)
    static let red = Color(red: 177.0/255, green: 65.0/255, blue: 65.0/255)
    static let softGreen = Color(red: 144.0/255, green: 196.0/255, blue: 134.0/255)
}

private enum GoalPalmMood: String, CaseIterable {
    case small, normal, growing, blooming
    case tired, wilted, annoyed

    var imageName: String {
        "palm_\(rawValue)"
    }
}

// الريال يسار الرقم
private struct GoalAmount: View {
    let amount: Double
    var color: Color = GoalColors.green
    var size: CGFloat = 16

    var body: some View {
        HStack(spacing: 5) {
            Text(amount, format: .number.precision(.fractionLength(0...2)))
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

// قريدينت يغطي صفحة الأهداف كاملة
private struct GoalsGradient: View {
    @State private var moving = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                GoalColors.cream

                Ellipse()
                    .fill(GoalColors.lime.opacity(0.38))
                    .frame(
                        width: geo.size.width * 1.4,
                        height: geo.size.height * 0.7
                    )
                    .blur(radius: 75)
                    .offset(
                        x: moving ? 90 : -80,
                        y: -geo.size.height * 0.3
                    )

                Ellipse()
                    .fill(GoalColors.softGreen.opacity(0.30))
                    .frame(
                        width: geo.size.width * 1.3,
                        height: geo.size.height * 0.65
                    )
                    .blur(radius: 85)
                    .offset(
                        x: moving ? -90 : 90,
                        y: geo.size.height * 0.2
                    )

                Ellipse()
                    .fill(GoalColors.lime.opacity(0.24))
                    .frame(
                        width: geo.size.width * 1.2,
                        height: geo.size.height * 0.5
                    )
                    .blur(radius: 75)
                    .offset(
                        x: moving ? 70 : -60,
                        y: geo.size.height * 0.43
                    )
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(
                .easeInOut(duration: 5)
                    .repeatForever(autoreverses: true)
            ) {
                moving = true
            }
        }
    }
}

struct PalmView: View {
    @AppStorage("tal_goal_amount")
    private var goalAmount = 2000.0

    @State private var spentToday = 200.0
    @State private var savedToday = 360.0
    @State private var selectedMood: GoalPalmMood = .normal
    @State private var showEditGoal = false

    private let goalProgress = 0.80

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 0) {

                    HStack {
                        Text("حالة نخلتك اليوم")
                            .font(.system(size: 21, weight: .bold))
                            .foregroundStyle(.black)

                        Spacer()
                    }
                    .padding(.top, 32)

                    // النخلة الأصلية
                    GoalAnimatedPalm(mood: selectedMood)
                        .frame(maxWidth: .infinity)
                        .frame(height: 335)
                        .padding(.top, 32)
                        .padding(.bottom, 22)
                        .onLongPressGesture {
                            // مؤقت لعرض حالات النخلة للأستاذة
                            let moods = GoalPalmMood.allCases
                            guard let index = moods.firstIndex(of: selectedMood)
                            else { return }

                            selectedMood = moods[(index + 1) % moods.count]
                        }

                    // بطاقات الإنفاق والادخار
                    HStack(spacing: 16) {
                        moneyCard(
                            title: "لقد وفّرت :",
                            amount: savedToday,
                            color: GoalColors.green,
                            background: Color(red: 0.93, green: 0.97, blue: 0.92)
                        )

                        moneyCard(
                            title: "لقد أنفقت :",
                            amount: spentToday,
                            color: GoalColors.red,
                            background: Color(red: 1, green: 0.955, blue: 0.95)
                        )
                    }
                    .padding(.top, 8)

                    // الهدف: الرقم المستهدف فقط
                    VStack(spacing: 12) {
                        HStack(spacing: 6) {
                            Text("الهدف :")
                                .font(.system(size: 15, weight: .bold))

                            GoalAmount(amount: goalAmount, size: 15)

                            Spacer()

                            Button {
                                showEditGoal = true
                            } label: {
                                Image(systemName: "pencil")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundStyle(GoalColors.green)
                                    .frame(width: 34, height: 34)
                            }
                            .accessibilityLabel("تعديل الهدف")
                        }
                        .foregroundStyle(GoalColors.green)

                        // يبدأ من اليمين إلى اليسار
                        GeometryReader { bar in
                            ZStack(alignment: .trailing) {
                                Capsule()
                                    .fill(GoalColors.green.opacity(0.16))

                                Capsule()
                                    .fill(GoalColors.lime)
                                    .frame(
                                        width: bar.size.width * goalProgress
                                    )
                            }
                            .environment(\.layoutDirection, .leftToRight)
                        }
                        .frame(height: 12)
                    }
                    .padding(.horizontal, 17)
                    .padding(.vertical, 13)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 13))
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
        }
        .environment(\.layoutDirection, .rightToLeft)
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
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(color)

            GoalAmount(amount: amount, color: color, size: 15)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 70)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 11))
    }
}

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
                        TextField("اكتبي مبلغ الهدف", text: $amountText)
                            .keyboardType(.decimalPad)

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
                ToolbarItem(placement: .cancellationAction) {
                    Button("إلغاء") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("حفظ") {
                        let normalized = amountText
                            .replacingOccurrences(of: "٫", with: ".")
                            .replacingOccurrences(of: ",", with: "")

                        if let amount = Double(normalized), amount > 0 {
                            goalAmount = amount
                            dismiss()
                        }
                    }
                }
            }
            .onAppear {
                amountText = String(goalAmount)
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}

// حركة النخلة بدون رمش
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

            let slow = mood == .tired || mood == .wilted
            let sway = sin(t * (slow ? 0.45 : 0.85)) * (slow ? 0.7 : 1.5)
            let breathe = 1.0 + sin(t * 1.25) * 0.009
            let bob = sin(t * 1.1) * 2.5

            ZStack {
                Image(mood.imageName)
                    .resizable()
                    .scaledToFit()
                    .scaleEffect(1.24)
                    .scaleEffect(breathe, anchor: .bottom)
                    .rotationEffect(.degrees(sway), anchor: .bottom)
                    .offset(y: bob)

                if !reduceMotion &&
                    (mood == .growing || mood == .blooming) {

                    sparkle("sparkle_01", x: -105, y: -85, time: t)
                    sparkle("sparkle_02", x: 105, y: -105, time: t + 1.2)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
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
            .opacity(0.3 + 0.7 * abs(sin(time * 1.5)))
            .offset(x: x, y: y)
    }
}

#Preview {
    PalmView()
}

