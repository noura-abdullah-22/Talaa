import SwiftUI
import SwiftData

struct ContentView: View {

    // ٠ = الرئيسية، ١ = الأهداف، ٢ = السجل
    @State private var selectedTab = 0

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            switch selectedTab {
            case 0:
                ExpenseGuideView()

            case 1:
                PalmView()

            default:
                HistoryScreen()
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            AppTabBar(selected: $selectedTab)
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Expense.self, inMemory: true)
}
