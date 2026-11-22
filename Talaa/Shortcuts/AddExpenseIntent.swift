import AppIntents
import SwiftData

struct AddExpenseIntent: AppIntent {
    // الاسم اللي يطلع في تطبيق Shortcuts
    static var title: LocalizedStringResource = "سجّل مصروف"
    static var description = IntentDescription("يسجّل مصروف جديد في طلع")

    // يشتغل بالخلفية بدون ما يفتح التطبيق
    static var openAppWhenRun: Bool = false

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

        // المبلغ بأرقام عربية مهما كانت لغة الجوال
        let amountText = Fmt.amount(value)
        return .result(dialog: "انسجل \(amountText) ريال من \(merchant) في \(category.rawValue) 🌴")
    }
}

// يخلي "سجّل مصروف" يطلع تلقائياً في تطبيق Shortcuts وفي Siri
struct TalaaShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: AddExpenseIntent(),
            phrases: [
                "سجّل مصروف في \(.applicationName)",
                "Add expense in \(.applicationName)"
            ],
            shortTitle: "سجّل مصروف",
            systemImageName: "creditcard"
        )
    }
}
