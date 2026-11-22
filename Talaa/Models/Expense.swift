import Foundation
import SwiftData

@Model
class Expense {
    var amount: Double
    var merchant: String
    var date: Date
    var category: String = "اخرى"
    // طريقة الدفع للمدفوعات اليدوية (كاش / تحويل). فاضية لعمليات الـ Shortcut
    var method: String = ""

    init(amount: Double, merchant: String, date: Date = .now, category: String = "اخرى", method: String = "") {
        self.amount = amount
        self.merchant = merchant
        self.date = date
        self.category = category
        self.method = method
    }
}
