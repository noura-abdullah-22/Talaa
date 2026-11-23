import AppIntents
import SwiftData

struct AddExpenseIntent: AppIntent {
    // الاسم اللي يطلع في تطبيق Shortcuts
    static var title: LocalizedStringResource = "سجّل مصروف"
    static var description = IntentDescription("يسجّل مصروف جديد في طلع")

    // يشتغل بالخلفية بدون ما يفتح التطبيق
    static var openAppWhenRun: Bool = false

    // المعلومات اللي ياخذها من Shortcuts
    // نستقبل المبلغ كنص، لأن Wallet يرسله بأشكال مختلفة (مثل "SAR 1.50" أو "١٫٥٠ ر.س")
    @Parameter(title: "المبلغ")
    var amount: String

    @Parameter(title: "المحل")
    var merchant: String

    // وش يسوي لما ينادونه
    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let context = DataStore.container.mainContext
        guard let value = Self.number(from: amount), value > 0 else {
            return .result(dialog: "ما قدرت أقرا المبلغ: \(amount)")
        }
        let category = SpendingCategory.guess(from: merchant)
        let expense = Expense(amount: value, merchant: merchant, category: category.rawValue)

        context.insert(expense)
        try context.save()

        // المبلغ بأرقام عربية مهما كانت لغة الجوال
        let amountText = Fmt.amount(value)
        return .result(dialog: "انسجل \(amountText) ريال من \(merchant) في \(category.rawValue) 🌴")
    }

    // يطلع الرقم من أي نص فيه مبلغ (يدعم الأرقام العربية والفواصل)
    static func number(from text: String) -> Double? {
        let digits: [Character: Character] = [
            "٠": "0", "١": "1", "٢": "2", "٣": "3", "٤": "4",
            "٥": "5", "٦": "6", "٧": "7", "٨": "8", "٩": "9", "٫": "."
        ]
        let latin = String(text.map { digits[$0] ?? $0 })
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "٬", with: "")
        guard let match = latin.firstMatch(of: /\d+(\.\d+)?/) else { return nil }
        return Double(String(match.0))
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
