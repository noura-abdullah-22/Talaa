import SwiftUI

struct BudgetSetupView: View {
    @Binding var monthlyIncome: String
    @Binding var incomeDay: Int
    @Binding var dailyBudget: String
    @Binding var savingsGoal: String

    var onNext: () -> Void = {}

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
                                .labelsHidden()
                                .tint(incomeDay == 0 ? inputGray : filledGreen)

                                Spacer(minLength: 8)

                                Image(systemName: "calendar")
                                    .foregroundColor(incomeDay == 0 ? inputGray : filledGreen)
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
