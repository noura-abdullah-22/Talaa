import SwiftUI

struct HowItWorksPage: View {
    let onNext: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text("كيف تشتغل؟")
                .font(.system(size: 29, weight: .bold))
                .foregroundStyle(Color.appPrimary)

            Text("ما تحتاج تكتب شي بنفسك")
                .font(.system(size: 17))
                .foregroundStyle(Color.appPrimary.opacity(0.8))
                .padding(.top, 8)

            VStack(spacing: 16) {
                StepCard(number: "١", title: "ادفع بـ Apple Pay", icon: "creditcard.fill")
                StepCard(number: "٢", title: "ينسجل مصروفك لحاله", icon: "checkmark.circle.fill")
                StepCard(number: "٣", title: "وفّر، ونخلتك تكبر", icon: "tree")
            }
            .padding(.top, 32)

            HStack(spacing: 6) {
                Image(systemName: "lock.fill")
                Text("بدون ربط بنكي، وكل شي على جوالك")
            }
            .font(.system(size: 14, weight: .bold))
            .foregroundStyle(Color.appPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .overlay(Capsule().stroke(Color.appPrimary, lineWidth: 1))
            .padding(.top, 24)

            Spacer()

            PrimaryButton(title: "التالي", action: onNext)
        }
        .padding(.horizontal, 16)
        .padding(.top, 40)
        .padding(.bottom, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
    }
}

#Preview {
    HowItWorksPage { }
        .environment(\.layoutDirection, .rightToLeft)
}
