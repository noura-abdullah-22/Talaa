


import SwiftUI

struct ContentView: View {
    @State private var showSplash = true
    @State private var selectedTab = 1

    var body: some View {
        ZStack {
            if showSplash {
                WelcomeView()
                    .transition(.opacity)
            } else {
                VStack(spacing: 0) {
                    Group {
                        switch selectedTab {
                        case 0:
                            placeholder("الرئيسية")
                        case 2:
                            placeholder("السجل")
                        default:
                            PalmView()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    bottomTabs
                }
                .transition(.opacity)
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
        .task {
            guard showSplash else { return }
            try? await Task.sleep(for: .seconds(3.2))

            withAnimation(.easeInOut(duration: 0.4)) {
                showSplash = false
            }
        }
    }

    private var bottomTabs: some View {
        HStack(spacing: 0) {
            tab("الرئيسية", icon: "house", index: 0)
            tab("الأهداف", icon: "scope", index: 1)
            tab("السجل", icon: "clock.arrow.circlepath", index: 2)
        }
        .padding(.vertical, 13)
        .background(.white)
        .clipShape(Capsule())
        .padding(.horizontal, 30)
        .padding(.bottom, 12)
        .background(Color(red: 248/255, green: 250/255, blue: 247/255))
    }

    private func tab(
        _ title: String,
        icon: String,
        index: Int
    ) -> some View {
        Button {
            selectedTab = index
        } label: {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 19))

                Text(title)
                    .font(.system(size: 12))
            }
            .foregroundStyle(
                selectedTab == index
                    ? Color(red: 21/255, green: 67/255, blue: 38/255)
                    : .gray
            )
            .frame(maxWidth: .infinity)
        }
    }

    private func placeholder(_ title: String) -> some View {
        Text(title)
            .font(.title2.bold())
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(red: 248/255, green: 250/255, blue: 247/255))
    }
}

#Preview {
    ContentView()
}
