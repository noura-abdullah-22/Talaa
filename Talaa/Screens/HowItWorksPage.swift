import SwiftUI

struct HowItWorksPage: View {
    let onNext: () -> Void

    // يشغّل دخول البطاقات وحدة ورا الثانية
    @State private var appeared = false

    private let steps: [(number: String, title: String, icon: String, animation: StepIconAnimation)] = [
        ("١", "ادفع بـ Apple Pay", "creditcard.fill", .wiggle),
        ("٢", "ينسجل مصروفك لحاله", "checkmark.circle.fill", .bounce),
        ("٣", "وفّر، ونخلتك تكبر", "tree", .breathe)
    ]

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
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    StepCard(
                        number: step.number,
                        title: step.title,
                        icon: step.icon,
                        iconAnimation: step.animation
                    )
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 24)
                    .animation(
                        .spring(duration: 0.5, bounce: 0.3).delay(Double(index) * 0.15),
                        value: appeared
                    )
                }
            }
            .padding(.top, 32)
            .onAppear { appeared = true }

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
        .background(AppGradientBackground())
    }
}

#Preview {
    HowItWorksPage { }
        .environment(\.layoutDirection, .rightToLeft)
}
