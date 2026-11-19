
import SwiftUI

struct ContentView: View {

    // ٠ = الرئيسية، ١ = الأهداف، ٢ = السجل
    @State var selectedTab = 1

    private let green = Color(
        red: 21 / 255,
        green: 67 / 255,
        blue: 38 / 255
    )

    private let background = Color(
        red: 248 / 255,
        green: 250 / 255,
        blue: 247 / 255
    )

    var body: some View {
        ZStack {
            background.ignoresSafeArea()

            switch selectedTab {
            case 0:
                placeholder("الرئيسية")

            case 1:
                PalmView()

            case 2:
                HistoryScreen()

            default:
                PalmView()
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            tabBar
                .padding(.bottom, 6)
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    // MARK: - Tab Bar

    private var tabBar: some View {
        HStack(spacing: 0) {

            tabItem(
                index: 0,
                title: "الرئيسية",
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
                            size: 23,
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
            .foregroundStyle(green)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background {
                Capsule()
                    .fill(
                        selectedTab == index
                            ? Color.black.opacity(0.10)
                            : .clear
                    )
            }
        }
        .buttonStyle(.plain)
    }

    private func placeholder(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 24, weight: .bold))
            .foregroundStyle(green)
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
            .background(
                background.ignoresSafeArea()
            )
    }
}

#Preview {
    ContentView()
}
