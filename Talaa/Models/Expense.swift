import Foundation
import SwiftData

@Model
class Expense {
    var amount: Double
    var merchant: String
    var date: Date
    var category: String = "اخرى"

    init(amount: Double, merchant: String, date: Date = .now, category: String = "اخرى") {
        self.amount = amount
        self.merchant = merchant
        self.date = date
        self.category = category
    }
}
