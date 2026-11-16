import SwiftUI

struct PrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.appPrimary, in: RoundedRectangle(cornerRadius: 18))
        }
    }
}

#Preview {
    PrimaryButton(title: "ابدأ") { }
        .padding(16)
}
