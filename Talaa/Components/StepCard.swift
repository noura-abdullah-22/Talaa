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
                    Text(line)
                        .font(.system(size: 14))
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

    // يطبّق حركة الأيقونة حسب النوع (وتوقف تلقائياً مع "تقليل الحركة")
    @ViewBuilder
    private func animatedIcon(_ base: some View) -> some View {
        switch iconAnimation {
        case .wiggle:
            base.symbolEffect(.wiggle.byLayer, options: .repeat(.periodic(delay: 1.5)))
        case .bounce:
            base.symbolEffect(.bounce.up.byLayer, options: .repeat(.periodic(delay: 1.5)))
        case .breathe:
            base.symbolEffect(.breathe.pulse.byLayer, options: .repeat(.continuous))
        case nil:
            base
        }
    }
}

#Preview {
    StepCard(number: "١", title: "ادفع بـ Apple Pay", icon: "creditcard.fill", iconAnimation: .wiggle)
        .padding(16)
        .environment(\.layoutDirection, .rightToLeft)
}
