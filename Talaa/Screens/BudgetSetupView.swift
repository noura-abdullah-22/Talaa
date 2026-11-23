import SwiftUI

struct BudgetSetupView: View {
    @Binding var monthlyIncome: String
    @Binding var incomeDay: Int
    @Binding var dailyBudget: String
    @Binding var savingsGoal: String

    var onNext: () -> Void = {}
    
    // آخر رقم حسبناه تلقائي، عشان نعرف إذا المستخدم غيّره بنفسه
    @State private var lastSuggestion = ""

    // (الدخل − الهدف) ÷ أيام الشهر المالي
    private var suggestedDaily: String? {
        guard let income = Fmt.parse(monthlyIncome), income > 0 else { return nil }
        let goal = Fmt.parse(savingsGoal) ?? 0
        let month = BudgetPeriod.currentMonth(incomeDay: incomeDay)
        let days = max(Calendar.current.dateComponents([.day], from: month.start, to: month.end).day ?? 30, 1)
        let daily = max((income - goal) / Double(days), 0)
        return Fmt.amount(daily.rounded(.down))
    }

    private func updateSuggestion() {
        guard let suggestion = suggestedDaily else { return }
        // نعبّيها بس إذا فاضية أو فيها رقمنا القديم
        if dailyBudget.isEmpty || dailyBudget == lastSuggestion {
            dailyBudget = suggestion
        }
        lastSuggestion = suggestion
    }

    private let olive = Color(
        red: 80 / 255,
        green: 94 / 255,
        blue: 43 / 255
    )

    private let green = Color(
        red: 17 / 255,
        green: 70 / 255,
        blue: 42 / 255
    )

    private let inputGray = Color(
        red: 107 / 255,
        green: 108 / 255,
        blue: 108 / 255
    )

    // نفس الأخضر المستخدم في صفحة EditBudgetView
    private let filledGreen = Color(
        red: 74 / 255,
        green: 86 / 255,
        blue: 35 / 255
    )

    // رمادي وهو فاضي، وأخضر أول ما المستخدم يدخل قيمة
    private func inputColor(_ text: String) -> Color {
        text.isEmpty ? inputGray : filledGreen
    }

    var body: some View {
        ZStack {
            AppGradientBackground()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 32) {
                        Text("أدخل ميزانيتك")
                            .font(.title2)
                            .bold()
                            .frame(
                                maxWidth: .infinity,
                                alignment: .leading
                            )
                            .padding(.bottom, 28)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("الدخل الشهري")
                                .font(.subheadline)
                                .bold()

                            Divider()

                            HStack {
                                TextField(
                                    "",
                                    text: $monthlyIncome,
                                    prompt: Text("ادخل المبلغ")
                                        .foregroundColor(inputGray)
                                )
                                .keyboardType(.decimalPad)
                                .arabicDigits($monthlyIncome)
                                .foregroundColor(inputColor(monthlyIncome))
                                .environment(\.layoutDirection, .leftToRight)
                                .multilineTextAlignment(.trailing)

                                Image("SaudiRiyal")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 24, height: 24)
                                    .foregroundColor(inputColor(monthlyIncome))
                            }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("تاريخ استلام الدخل")
                                .font(.subheadline)
                                .bold()

                            Divider()

                            HStack {
                                Picker(selection: $incomeDay) {
                                    Text("اختر اليوم")
                                        .tag(0)

                                    ForEach(1...31, id: \.self) { day in
                                        let dayText = day.formatted(.number.locale(Locale(identifier: "ar_SA")))

                                        Text("اليوم \(dayText) من كل شهر")
                                            .tag(day)
                                    }
                                } label: {
                                    Text("تاريخ استلام الدخل")
                                }
                                .pickerStyle(.menu)
                                .fixedSize()
                                .labelsHidden()
                                .tint(incomeDay == 0 ? inputGray : filledGreen)

                                Spacer(minLength: 8)

                                Image(systemName: "calendar")
                                    .foregroundColor(incomeDay == 0 ? inputGray : filledGreen)
                            }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("هدف الادخار الشهري")
                                .font(.subheadline)
                                .bold()

                            Divider()

                            HStack {
                                TextField(
                                    "",
                                    text: $savingsGoal,
                                    prompt: Text("كم تبغى توفر؟")
                                        .foregroundColor(inputGray)
                                )
                                .keyboardType(.decimalPad)
                                .arabicDigits($savingsGoal)
                                .foregroundColor(inputColor(savingsGoal))
                                .environment(\.layoutDirection, .leftToRight)
                                .multilineTextAlignment(.trailing)

                                Image("SaudiRiyal")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 24, height: 24)
                                    .foregroundColor(inputColor(savingsGoal))
                            }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("الميزانيه اليوميه")
                                .font(.subheadline)
                                .bold()
                            

                            Divider()

                            HStack {
                                TextField(
                                    "",
                                    text: $dailyBudget,
                                    prompt: Text("حدد المبلغ")
                                        .foregroundColor(inputGray)
                                )
                                .keyboardType(.decimalPad)
                                .arabicDigits($dailyBudget)
                                .foregroundColor(inputColor(dailyBudget))
                                .environment(\.layoutDirection, .leftToRight)
                                .multilineTextAlignment(.trailing)

                                Image("SaudiRiyal")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 24, height: 24)
                                    .foregroundColor(inputColor(dailyBudget))
                            }
                            Text("حسبناها لك من دخلك وهدفك، وتقدر تغيّرها")
                                .font(.caption)
                                .foregroundColor(inputGray)
                        }
                    }
                    .padding(.top, 60)
                }
                .scrollDismissesKeyboard(.interactively)

                Spacer(minLength: 24)

                Button {
                    onNext()
                } label: {
                    Text("التالي")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(green)
                        .clipShape(Capsule())
                }
                .padding(.bottom, 60)

               
            }
            .padding(.horizontal, 16)
            .foregroundColor(olive)
        }
        .environment(\.layoutDirection, .rightToLeft)
        
        .onChange(of: monthlyIncome) { updateSuggestion() }
        .onChange(of: savingsGoal) { updateSuggestion() }
        .onChange(of: incomeDay) { updateSuggestion() }
    }
}

#Preview {
    // حقلين معبّيين (أخضر) وحقلين فاضيين (رمادي) عشان يبان الفرق
    BudgetSetupView(
        monthlyIncome: .constant("٨٠٠"),
        incomeDay: .constant(27),
        dailyBudget: .constant(""),
        savingsGoal: .constant("")
    )
}
