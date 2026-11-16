import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            Color(
                red: 247 / 255,
                green: 249 / 255,
                blue: 247 / 255
            )
            .ignoresSafeArea()

            Image("TalLogo")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 260)
                .padding(.horizontal, 16)
        }
    }
}

#Preview {
    SplashView()
}
