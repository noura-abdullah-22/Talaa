import Foundation
import SwiftData

@Model
class Expense {
    var amount: Double
    var merchant: String
    var date: Date

    init(amount: Double, merchant: String, date: Date = .now) {
        self.amount = amount
        self.merchant = merchant
        self.date = date
    }
}
