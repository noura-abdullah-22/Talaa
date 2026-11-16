import SwiftUI

struct WelcomePage: View {
    let onNext: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            Text("خلّ نخلتك تكبر\nمع كل ريال توفّره")
                .font(.system(size: 29, weight: .bold))
                .lineSpacing(6)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.appPrimary)

            Text("مصروفك اليومي ينحسب لحاله")
                .font(.system(size: 17))
                .foregroundStyle(Color.appPrimary.opacity(0.8))

            Spacer()

            PrimaryButton(title: "ابدأ", action: onNext)
        }
        .padding(.horizontal, 16)
        .padding(.top, 40)
        .padding(.bottom, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
    }
}

#Preview {
    WelcomePage { }
}
