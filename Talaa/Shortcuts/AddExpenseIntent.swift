import AppIntents
import SwiftData

struct AddExpenseIntent: AppIntent {
    // الاسم اللي يطلع في تطبيق Shortcuts
    static var title: LocalizedStringResource = "سجّل مصروف"
    static var description = IntentDescription("يسجّل مصروف جديد في طلع")

    // المعلومات اللي ياخذها من Shortcuts
    @Parameter(title: "المبلغ")
    var amount: IntentCurrencyAmount

    @Parameter(title: "المحل")
    var merchant: String

    // وش يسوي لما ينادونه
    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let context = DataStore.container.mainContext
        let value = NSDecimalNumber(decimal: amount.amount).doubleValue
        let category = SpendingCategory.guess(from: merchant)
        let expense = Expense(amount: value, merchant: merchant, category: category.rawValue)

        context.insert(expense)
        try context.save()

        return .result(dialog: "انسجل \(value, format: .number) ريال من \(merchant) في \(category.rawValue) 🌴")
    }
}
