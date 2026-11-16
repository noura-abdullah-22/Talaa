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

    private let inputGreen = Color(
        red: 0 / 255,
        green: 128 / 255,
        blue: 40 / 255
    )

    var body: some View {
        ZStack {
            Color(
                red: 247 / 255,
                green: 249 / 255,
                blue: 247 / 255
            )
            .ignoresSafeArea()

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
                                        .foregroundColor(inputGreen)
                                )
                                .keyboardType(.decimalPad)
                                .foregroundColor(inputGreen)
                                .environment(\.layoutDirection, .leftToRight)
                                .multilineTextAlignment(.trailing)

                                Image("SaudiRiyal")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 24, height: 24)
                                    .foregroundColor(inputGreen)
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
                                .tint(inputGreen)

                                Spacer(minLength: 8)

                                Image(systemName: "calendar")
                                    .foregroundColor(inputGreen)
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
                                        .foregroundColor(inputGreen)
                                )
                                .keyboardType(.decimalPad)
                                .foregroundColor(inputGreen)
                                .environment(\.layoutDirection, .leftToRight)
                                .multilineTextAlignment(.trailing)

                                Image("SaudiRiyal")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 24, height: 24)
                                    .foregroundColor(inputGreen)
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
                                        .foregroundColor(inputGreen)
                                )
                                .keyboardType(.decimalPad)
                                .foregroundColor(inputGreen)
                                .environment(\.layoutDirection, .leftToRight)
                                .multilineTextAlignment(.trailing)

                                Image("SaudiRiyal")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 24, height: 24)
                                    .foregroundColor(inputGreen)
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
                .padding(.bottom, 48)

                HStack(spacing: 8) {
                    Circle().fill(Color.gray.opacity(0.5))
                    Circle().fill(Color.gray.opacity(0.5))
                    Circle().fill(olive)
                    Circle().fill(Color.gray.opacity(0.5))
                }
                .frame(height: 8)
                .fixedSize()
                .padding(.bottom, 16)
            }
            .padding(.horizontal, 16)
            .foregroundColor(olive)
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}

#Preview {
    BudgetSetupView(
        monthlyIncome: .constant(""),
        incomeDay: .constant(0),
        dailyBudget: .constant(""),
        savingsGoal: .constant("")
    )
}
