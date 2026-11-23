import SwiftUI

struct ActivationPage: View {
    let onFinish: () -> Void

    // رقم الخطوة اللي وصلها المستخدم (١، ٢، ٣)
    @State private var step = 1

    // دخول البطاقة: تظهر تدريجياً وهي طالعة من مسافة قصيرة تحت
    private var stepTransition: AnyTransition {
        .asymmetric(
            insertion: .opacity.combined(with: .offset(y: 16)),
            removal: .opacity
        )
    }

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
                        "افتح Shortcuts، وروح لـ Automation",
                        "اضغط +، واختر Wallet"
                    ],
                    image: "ShortcutsIcon"
                )

                if step >= 2 {
                    StepCard(
                        number: "٢",
                        title: "اربطها بالتطبيق",
                        details: [
                            "ابحث تحت عن طَلع",
                            "اختر سجّل مصروف"
                        ],
                        icon: "link"
                    )
                    .transition(stepTransition)
                }

                if step >= 3 {
                    StepCard(
                        number: "٣",
                        title: "حدد المعلومات",
                        details: [
                            "اضغط على المبلغ، واختر Select Variable",
                            "اختر Shortcut Input",
                            "خلّ النوع Transaction، واختر Amount",
                            "سوّ نفس الشي للمحل، واختر Merchant",
                            "طفّ Show When Run"
                        ],
                        icon: "square.and.pencil"
                    )
                    .transition(stepTransition)
                }
            }
            .padding(.top, 32)

            if step >= 3 {
                Text("يسجّل مشترياتك اللي تدفعها بالجوال في المحلات، من بعد التفعيل")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.appSecondaryText)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 12)
                    // مسافة متوسطة عن بطاقة "حدد المعلومات": لا قريبة ولا بعيدة
                    .padding(.top, 24)
                    // تطلع بعد البطاقة بلحظة عشان تبان طبيعية
                    .transition(
                        .opacity
                            .animation(.easeInOut(duration: 0.6).delay(0.35))
                    )
            }

            Spacer()

            PrimaryButton(title: step < 3 ? "التالي" : "فعّلتها، يلا نبدأ") {
                if step < 3 {
                    // أبطأ وأنعم: البطاقة تتدرّج بهدوء بدل ما تقفز
                    withAnimation(.smooth(duration: 0.8)) {
                        step += 1
                    }
                } else {
                    onFinish()
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 40)
        .padding(.bottom, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppGradientBackground())
    }
}

#Preview {
    ActivationPage { }
        .environment(\.layoutDirection, .rightToLeft)
}
