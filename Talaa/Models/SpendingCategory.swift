import Foundation

enum SpendingCategory: String, CaseIterable {
    // نفس أسماء الشارت في ExpenseGuideView بالضبط
    case home = "المنزل"
    case food = "الاكل"
    case card = "البطاقة الائتمانية"
    case shopping = "التسوق"
    case other = "اخرى"

    // يخمّن الفئة من اسم المحل
    static func guess(from merchant: String) -> SpendingCategory {
        let name = merchant.lowercased()

        let food = ["cafe", "coffee", "starbucks", "barns", "dunkin", "mcdonald",
                    "kfc", "albaik", "burger", "pizza", "restaurant", "jahez",
                    "hungerstation", "مطعم", "كافيه", "قهوة"]
        let shopping = ["zara", "h&m", "noon", "amazon", "shein", "mall",
                        "jarir", "extra", "centrepoint", "ikea"]
        let home = ["panda", "danube", "tamimi", "othaim", "lulu", "carrefour",
                    "nahdi", "stc", "mobily", "zain", "كهرباء", "تميمي"]

        if food.contains(where: { name.contains($0) }) { return .food }
        if shopping.contains(where: { name.contains($0) }) { return .shopping }
        if home.contains(where: { name.contains($0) }) { return .home }
        return .other
    }
}
