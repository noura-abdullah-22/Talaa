import SwiftUI

struct ActivationPage: View {
    let onFinish: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text("فعّلها مرة وحدة بس")
                .font(.system(size: 29, weight: .bold))
                .foregroundStyle(Color.appPrimary)

            Text("وبعدها كل مصاريفك تنسجل لحالها")
                .font(.system(size: 17))
                .foregroundStyle(Color.appPrimary.opacity(0.8))
                .padding(.top, 8)

            VStack(spacing: 16) {
                StepCard(
                    number: "١",
                    title: "سوّ الأتمتة",
                    details: [
                        "افتح Shortcuts ← Automation ← +",
                        
                        "اختر Wallet وحدد بطاقاتك",
                        
                        "اختر Run Immediately"
                    ],
                    image: "ShortcutsIcon"                )
                StepCard(
                    number: "٢",
                    title: "اربطها بالتطبيق",
                    details: [
                        "اضغط New Blank Automation",
                        "اختر سجّل مصروف من تطبيقنا"
                    ],
                    icon: "link"
                )
                StepCard(
                    number: "٣",
                    title: "حدد المعلومات",
                    details: [
                        "المبلغ ← Amount، المحل ← Merchant",
                        "اضغط Done"
                    ],
                    icon: "square.and.pencil"
                )
            }
            .padding(.top, 32)

            Text("يبدأ تسجيل عملياتك المدعومة بعد تفعيل التتبع، بدون استيراد عملياتك السابقة")
                .font(.system(size: 13))
                .foregroundStyle(Color.appSecondaryText)
                .multilineTextAlignment(.center)
                .padding(.top, 12)

            Spacer()

            PrimaryButton(title: "فعّلتها، يلا نبدأ", action: onFinish)
        }
        .padding(.horizontal, 16)
        .padding(.top, 40)
        .padding(.bottom, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
    }
}

#Preview {
    ActivationPage { }
        .environment(\.layoutDirection, .rightToLeft)
}
