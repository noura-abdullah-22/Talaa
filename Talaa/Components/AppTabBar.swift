import SwiftUI

// MARK: - Shared Tab Bar
// شريط التبويبات المشترك بين الصفحات
// ٠ = الرئيسية، ١ = الأهداف، ٢ = السجل
struct AppTabBar: View {
    @Binding var selected: Int

    // الترتيب في RTL: الأول يمين
    private let tabs: [(title: String, icon: String)] = [
        ("الرئيسية", "house.fill"),
        ("الأهداف", "target"),
        ("السجل", "clock.arrow.circlepath")
    ]

    private let green = Color(
        red: 21 / 255,
        green: 67 / 255,
        blue: 38 / 255
    )

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs.indices, id: \.self) { index in
                tabItem(index: index)
            }
        }
        .padding(4)
        .background {
            Capsule()
                .fill(Color(white: 0.96))
                .overlay {
                    Capsule()
                        .stroke(Color.black.opacity(0.06), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
        }
        .padding(.horizontal, 20)
    }

    private func tabItem(index: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selected = index
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: tabs[index].icon)
                    .font(.system(size: 23, weight: .semibold))

                Text(tabs[index].title)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(green)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background {
                Capsule()
                    .fill(selected == index ? Color.black.opacity(0.10) : .clear)
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    AppTabBar(selected: .constant(0))
        .environment(\.layoutDirection, .rightToLeft)
}
