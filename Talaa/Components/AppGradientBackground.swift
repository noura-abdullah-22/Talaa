import SwiftUI

// خلفية الصفحات الموحّدة — تعرض تصميم لمى (TalAnimatedBackground)
// عشان كل الصفحات تطلع بنفس الخلفية المتحركة
struct AppGradientBackground: View {
    var body: some View {
        TalAnimatedBackground()
    }
}

#Preview {
    AppGradientBackground()
}
