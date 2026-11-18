import Foundation
import SwiftData

enum DataStore {
    static let container: ModelContainer = {
        do {
            return try ModelContainer(for: Expense.self)
        } catch {
            fatalError("ما قدرنا نجهز مكان الحفظ: \(error)")
        }
    }()
}



