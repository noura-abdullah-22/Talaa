
import SwiftUI

struct ContentView: View {

    @State private var showSplash = true
    @State private var selectedTab = 1

    private let darkGreen = Color(
        red: 0.137,
        green: 0.267,
        blue: 0.169
    )

    var body: some View {
        ZStack {
            if showSplash {
                WelcomeView()
                    .transition(.opacity)
            } else {
                ZStack {
                    // نبقي صفحة الأهداف موجودة
                    // حتى لا يُعاد إنشاؤها عند تبديل التبويبات
                    PalmView()
                        .opacity(selectedTab == 1 ? 1 : 0)
                        .allowsHitTesting(selectedTab == 1)

                    if selectedTab == 0 {
                        placeholder("الرئيسة")
                    }

                    if selectedTab == 2 {
                        placeholder("السجل")
                    }
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    tabBar
                        .padding(.bottom, 2)
                }
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
        .task {
            guard showSplash else { return }

            try? await Task.sleep(for: .seconds(3.2))

            withAnimation(.easeInOut(duration: 0.35)) {
                showSplash = false
            }
        }
    }

    // MARK: - Tab Bar
    // نفس تنسيق الكود المرجعي

    private var tabBar: some View {
        HStack(spacing: 0) {
            tabItem(
                index: 0,
                title: "الرئيسة",
                icon: "house.fill"
            )

            tabItem(
                index: 1,
                title: "الأهداف",
                icon: "target"
            )

            tabItem(
                index: 2,
                title: "السجل",
                icon: "clock.arrow.circlepath"
            )
        }
        .padding(4)
        .background {
            Capsule()
                .fill(Color(white: 0.96))
                .overlay {
                    Capsule()
                        .stroke(
                            Color.black.opacity(0.06),
                            lineWidth: 1
                        )
                }
                .shadow(
                    color: .black.opacity(0.08),
                    radius: 8,
                    y: 2
                )
        }
        .padding(.horizontal, 20)
    }

    private func tabItem(
        index: Int,
        title: String,
        icon: String
    ) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = index
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(
                        .system(
                            size: 24,
                            weight: .semibold
                        )
                    )

                Text(title)
                    .font(
                        .system(
                            size: 12,
                            weight: .semibold
                        )
                    )
            }
            .foregroundStyle(darkGreen)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background {
                Capsule()
                    .fill(
                        selectedTab == index
                            ? Color.black.opacity(0.1)
                            : Color.clear
                    )
            }
        }
        .buttonStyle(.plain)
    }

    private func placeholder(_ title: String) -> some View {
        Text(title)
            .font(.title2.bold())
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
            .background(
                Color(
                    red: 248.0 / 255,
                    green: 250.0 / 255,
                    blue: 247.0 / 255
                )
                .ignoresSafeArea()
            )
    }
}

#Preview {
    ContentView()
}
