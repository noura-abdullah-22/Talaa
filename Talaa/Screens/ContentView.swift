import SwiftUI

struct ContentView: View {
    // يتذكر إذا المستخدم خلّص الأونبوردنق، حتى لو سكّر التطبيق
    @AppStorage("didFinishOnboarding") private var didFinishOnboarding = false
    @State private var showSplash = true

    var body: some View {
        ZStack {
            if showSplash {
                SplashView()
                    .transition(.opacity)
            } else if !didFinishOnboarding {
                OnboardingView {
                    didFinishOnboarding = true
                }
                .transition(.opacity)
            } else {
                MainTabView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: showSplash)
        .animation(.easeInOut(duration: 0.4), value: didFinishOnboarding)
        .task {
            // الشعار يظهر ثانية ونص وبعدين يختفي
            try? await Task.sleep(for: .seconds(1.5))
            showSplash = false
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("الرئيسية", systemImage: "house") {
                Text("الرئيسية")
            }
            Tab("الأهداف", systemImage: "target") {
                PalmView()
            }
            Tab("السجل", systemImage: "list.bullet") {
                Text("السجل")
            }
        }
        .tint(Color.appPrimary)
        .environment(\.layoutDirection, .rightToLeft)
    }
}

#Preview {
    ContentView()
}
