import SwiftUI

extension Color {
    // ألوان التطبيق
    static let appBackground = Color(hex: "F8FAF7")   // الخلفية 60%
    static let appPrimary    = Color(hex: "154326")   // الأخضر الغامق 30%
    static let appAccent     = Color(hex: "DCFA76")   // الأخضر الفاتح 10%
    static let appSecondaryText = Color(hex: "7A6E5A") // النص الرمادي

    // يحوّل كود اللون (مثل F8FAF7) للون
    init(hex: String) {
        var value: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&value)
        self.init(
            red:   Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8)  & 0xFF) / 255,
            blue:  Double(value & 0xFF) / 255
        )
    }
}
