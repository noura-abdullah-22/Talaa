import SwiftUI

struct OnboardingView: View {
    let onFinish: () -> Void

    @State private var page = 0

    // بيانات صفحة الميزانية
    @State private var monthlyIncome = ""
    @State private var incomeDay = 0
    @State private var dailyBudget = ""
    @State private var savingsGoal = ""

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch page {
                case 0:
                    WelcomePage { page = 1 }
                case 1:
                    HowItWorksPage { page = 2 }
                case 2:
                    BudgetSetupView(
                        monthlyIncome: $monthlyIncome,
                        incomeDay: $incomeDay,
                        dailyBudget: $dailyBudget,
                        savingsGoal: $savingsGoal
                    ) { page = 3 }
                default:
                    ActivationPage(onFinish: onFinish)
                }
            }
            .transition(.push(from: .trailing))

            PageDots(count: 4, current: page) { page = $0 }
                .padding(.bottom, 24)
        }
        // سهم الرجوع: يطلع من الصفحة الثانية وطالع
        .overlay(alignment: .topLeading) {
            if page > 0 {
                Button {
                    page -= 1
                } label: {
                    Image(systemName: "chevron.backward")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.appPrimary)
                        .frame(width: 44, height: 44)
                        .background(.white, in: Circle())
                        .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
                }
                .padding(.leading, 16)
                .padding(.top, 4)
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: page)
        .environment(\.layoutDirection, .rightToLeft)
    }
}

#Preview {
    OnboardingView { }
}
