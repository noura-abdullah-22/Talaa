import SwiftUI

struct PageDots: View {
    let count: Int
    let current: Int
    var onSelect: (Int) -> Void = { _ in }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(index == current ? Color.appPrimary : Color.appPrimary.opacity(0.25))
                    .frame(width: 8, height: 8)
                    .padding(6)
                    .contentShape(Rectangle())
                    .onTapGesture { onSelect(index) }
            }
        }
    }
}

#Preview {
    PageDots(count: 4, current: 0)
}
