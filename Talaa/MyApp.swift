
import SwiftUI
import SwiftData

@main
struct MyApp: App {

    var body: some Scene {
        WindowGroup {
            RootView()
                // التطبيق دايم على الوضع الفاتح، حتى لو الجوال على الداكن
                .preferredColorScheme(.light)
        }
        .modelContainer(DataStore.container)
    }
}

// يتحكم بتسلسل الشاشات: Splash ← الترحيب (أول مرة بس) ← التطبيق
struct RootView: View {
    @AppStorage(BudgetKeys.hasOnboarded) private var hasOnboarded = false
    @State private var showSplash = true

    var body: some View {
        ZStack {
            if showSplash {
                // شاشة البداية بالشعار (ملف ContentView 2.swift)
                WelcomeView()
                    .transition(.opacity)
            } else if !hasOnboarded {
                OnboardingView { hasOnboarded = true }
                    .transition(.opacity)
            } else {
                ContentView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: showSplash)
        .animation(.easeInOut(duration: 0.4), value: hasOnboarded)
        .task {
            try? await Task.sleep(for: .seconds(1.5))
            showSplash = false
        }
    }
}
