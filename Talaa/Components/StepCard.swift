import SwiftUI

struct StepCard: View {
    let number: String
    let title: String
    var details: [String] = []
    var icon: String? = nil
    var image: String? = nil
    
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
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(Color.appPrimary)
            }
            
        }
        .padding(16)
        .background(.white, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.appPrimary, lineWidth: 1)
        )
    }
}

#Preview {
    StepCard(number: "١", title: "ادفع بـ Apple Pay", icon: "creditcard.fill")
        .padding(16)
        .environment(\.layoutDirection, .rightToLeft)
}
