import SwiftUI

struct EditBudgetView: View {
    @Environment(\.dismiss) private var dismiss

    @Binding var savedIncome: String
    @Binding var savedDay: Int
    @Binding var savedDailyBudget: String
    @Binding var savedSavingsGoal: String

    @State private var monthlyIncome = ""
    @State private var incomeDay = 0
    @State private var dailyBudget = ""
    @State private var savingsGoal = ""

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
        red: 74 / 255,
        green: 86 / 255,
        blue: 35 / 255
    )

    private let green = Color(
        red: 17 / 255,
        green: 70 / 255,
        blue: 42 / 255
    )

    var body: some View {
        ZStack {
            AppGradientBackground()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 32) {
                        VStack(alignment: .leading, spacing: 12) {
                            Button {
                                dismiss()
                            } label: {
                                Image(systemName: "arrow.uturn.backward")
                                    .font(.title3)
                                    .foregroundColor(green)
                            }

                            Text("تعديل الميزانيه")
                                .font(.title2)
                                .bold()

                            Text("حدث بياناتك الماليه بما يناسب احتياجاتك")
                                .font(.headline)
                        }
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                        .padding(.bottom, 8)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("الدخل الشهري")
                                .font(.subheadline)
                                .bold()

                            Divider()

                            HStack {
                                TextField(
                                    "ادخل المبلغ",
                                    text: $monthlyIncome
                                )
                                .keyboardType(.decimalPad)
                                .arabicDigits($monthlyIncome)
                                .environment(\.layoutDirection, .leftToRight)
                                .multilineTextAlignment(.trailing)

                                Image("SaudiRiyal")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 24, height: 24)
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
                                .tint(olive)

                                Spacer(minLength: 8)

                                Image(systemName: "calendar")
                                    .foregroundColor(olive)
                            }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("هدف الادخار الشهري")
                                .font(.subheadline)
                                .bold()

                            Divider()

                            HStack {
                                TextField(
                                    "كم تبغى توفر؟",
                                    text: $savingsGoal
                                )
                                .keyboardType(.decimalPad)
                                .arabicDigits($savingsGoal)
                                .environment(\.layoutDirection, .leftToRight)
                                .multilineTextAlignment(.trailing)

                                Image("SaudiRiyal")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 24, height: 24)
                            }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("الميزانيه اليوميه")
                                .font(.subheadline)
                                .bold()

                            Divider()

                            HStack {
                                TextField(
                                    "حدد المبلغ",
                                    text: $dailyBudget
                                )
                                .keyboardType(.decimalPad)
                                .arabicDigits($dailyBudget)
                                .environment(\.layoutDirection, .leftToRight)
                                .multilineTextAlignment(.trailing)

                                Image("SaudiRiyal")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 24, height: 24)
                            }
                            Text("حسبناها لك من دخلك وهدفك، وتقدر تغيّرها")
                                .font(.caption)
                                .opacity(0.7)
                        }
                    }
                    .padding(.top, 24)
                }
                .scrollDismissesKeyboard(.interactively)

                Spacer(minLength: 24)

                Button {
                    savedIncome = monthlyIncome
                    savedDay = incomeDay
                    savedDailyBudget = dailyBudget
                    savedSavingsGoal = savingsGoal
                    dismiss()
                } label: {
                    Text("حفظ التغييرات")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(green)
                        .clipShape(Capsule())
                }
                .padding(.bottom, 72)
            }
            .padding(.horizontal, 16)
            .foregroundColor(olive)
        }
        .environment(\.layoutDirection, .rightToLeft)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            monthlyIncome = savedIncome
            incomeDay = savedDay
            dailyBudget = savedDailyBudget
            savingsGoal = savedSavingsGoal
            lastSuggestion = suggestedDaily ?? ""
        }
        .onChange(of: monthlyIncome) { updateSuggestion() }
        .onChange(of: savingsGoal) { updateSuggestion() }
        .onChange(of: incomeDay) { updateSuggestion() }
    }
}

#Preview {
    EditBudgetView(
        savedIncome: .constant("١٠٠٠"),
        savedDay: .constant(27),
        savedDailyBudget: .constant("٣٠"),
        savedSavingsGoal: .constant("٥٠")
    )
}
