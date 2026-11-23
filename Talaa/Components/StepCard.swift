import SwiftUI

// نوع حركة الأيقونة (اختياري)
enum StepIconAnimation {
    case wiggle    // تهتز
    case bounce    // تنط لفوق
    case breathe   // تتنفس (تكبر وتصغر بهدوء)
}

struct StepCard: View {
    let number: String
    let title: String
    var details: [String] = []
    var icon: String? = nil
    var image: String? = nil
    var iconAnimation: StepIconAnimation? = nil
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // دائرة الرقم
            Text(number)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.appPrimary)
                .frame(width: 28, height: 28)
                .background(Color.appAccent, in: Circle())

            // العنوان والخطوات
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .bold))
                ForEach(details, id: \.self) { line in
                    HStack(alignment: .top, spacing: 6) {
                        Circle()
                            .fill(Color.appPrimary)
                            .frame(width: 4, height: 4)
                            .padding(.top, 7)
                        Text(line)
                            .font(.system(size: 14))
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .foregroundStyle(Color.appPrimary)

            Spacer()

            // الأيقونة
            if let image {
                Image(image)
                    .resizable()
                    .frame(width: 32, height: 32)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            } else if let icon {
                animatedIcon(
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundStyle(Color.appPrimary)
                )
            }
            
        }
        .padding(16)
        .background(.white, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.appPrimary, lineWidth: 1)
        )
    }

    // يطبّق حركة الأيقونة حسب النوع
    @ViewBuilder
    private func animatedIcon(_ base: some View) -> some View {
        if let iconAnimation {
            StepIconMotion(animation: iconAnimation) { base }
        } else {
            base
        }
    }
}

// حركة متكررة للأيقونة (تهتز / تنط / تتنفس) وتوقف مع "تقليل الحركة"
private struct StepIconMotion<Content: View>: View {
    let animation: StepIconAnimation
    @ViewBuilder let content: Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // كل حركة عبارة عن مراحل: ٠ = الوضع الطبيعي
    private let phases = [0, 1, 2, 3, 4]

    var body: some View {
        if reduceMotion {
            content
        } else {
            content.phaseAnimator(phases) { view, phase in
                view
                    .rotationEffect(.degrees(rotation(phase)))
                    .offset(y: offsetY(phase))
                    .scaleEffect(scale(phase))
            } animation: { phase in
                // وقفة قبل ما تبدأ الحركة من جديد
                let step: Animation = animation == .breathe
                    ? .easeInOut(duration: 0.6)
                    : .easeInOut(duration: 0.14)
                return phase == 1 ? step.delay(1.2) : step
            }
        }
    }

    private func rotation(_ phase: Int) -> Double {
        guard animation == .wiggle else { return 0 }
        return [0, 15, -15, 10, 0][phase]
    }

    private func offsetY(_ phase: Int) -> CGFloat {
        guard animation == .bounce else { return 0 }
        return [0, -8, 0, -4, 0][phase]
    }

    private func scale(_ phase: Int) -> CGFloat {
        switch animation {
        case .breathe: return [1, 1.25, 1, 1.25, 1][phase]
        case .bounce:  return [1, 1.15, 1, 1.08, 1][phase]
        case .wiggle:  return 1
        }
    }
}

#Preview {
    StepCard(number: "١", title: "ادفع بـ Apple Pay", icon: "creditcard.fill", iconAnimation: .wiggle)
        .padding(16)
        .environment(\.layoutDirection, .rightToLeft)
}
