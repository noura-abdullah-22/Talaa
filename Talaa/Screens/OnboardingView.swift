import SwiftUI

struct OnboardingView: View {
    let onFinish: () -> Void

    @State private var page = 0

    // بيانات صفحة الميزانية (تنحفظ وتنقرا من باقي الشاشات)
    @AppStorage(BudgetKeys.monthlyIncome) private var monthlyIncome = ""
    @AppStorage(BudgetKeys.incomeDay) private var incomeDay = 0
    @AppStorage(BudgetKeys.dailyBudget) private var dailyBudget = ""
    @AppStorage(BudgetKeys.goalAmount) private var goalAmount = 0.0
    @AppStorage(BudgetKeys.trackingStart) private var trackingStart = 0.0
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
                    ) {
                        // هدف الادخار يروح لشاشة النخلة
                        if let goal = Fmt.parse(savingsGoal), goal > 0 {
                            goalAmount = goal
                        }
                        // التوفير يبدأ يتحسب من اليوم اللي دخل فيه ميزانيته
                        trackingStart = Date().timeIntervalSince1970
                        page = 3
                    }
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
