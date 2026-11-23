import Foundation

// مفاتيح @AppStorage المشتركة بين الشاشات (الترحيب، تعديل الميزانية، الرئيسية، النخلة)
enum BudgetKeys {
    static let hasOnboarded  = "tal_has_onboarded"
    static let monthlyIncome = "tal_monthly_income"
    static let incomeDay     = "tal_income_day"
    static let dailyBudget   = "tal_daily_budget"
    static let goalAmount    = "tal_goal_amount"   // نفس المفتاح اللي تستخدمه شاشة النخلة
    static let trackingStart = "tal_tracking_start" // تاريخ بداية استخدام التطبيق (عشان التوفير يبدأ منه)
}

// الشهر المالي: يبدأ من يوم استلام الدخل بدل أول الشهر
enum BudgetPeriod {
    /// من آخر يوم استلام دخل لين يوم الاستلام الجاي.
    /// إذا ما حدد المستخدم يوم (٠) نرجع للشهر الميلادي العادي.
    static func currentMonth(incomeDay: Int, now: Date = .now, calendar: Calendar = .current) -> DateInterval {
        guard (1...31).contains(incomeDay) else {
            return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, duration: 0)
        }

        let today = calendar.startOfDay(for: now)
        let thisMonthStart = payday(incomeDay, inMonthOf: today, calendar: calendar)

        // إذا يوم الدخل لسه ما جا هالشهر، الشهر المالي بدأ من الشهر اللي قبل
        let start: Date
        if thisMonthStart <= today {
            start = thisMonthStart
        } else {
            let previousMonth = calendar.date(byAdding: .month, value: -1, to: today) ?? today
            start = payday(incomeDay, inMonthOf: previousMonth, calendar: calendar)
        }

        let nextMonth = calendar.date(byAdding: .month, value: 1, to: start) ?? start
        let end = payday(incomeDay, inMonthOf: nextMonth, calendar: calendar)
        return DateInterval(start: start, end: end)
    }

    /// عدد الأيام اللي مرت من الشهر المالي (شاملة اليوم)
    static func daysElapsed(incomeDay: Int, now: Date = .now, calendar: Calendar = .current) -> Int {
        let start = currentMonth(incomeDay: incomeDay, now: now, calendar: calendar).start
        let days = calendar.dateComponents([.day], from: start, to: calendar.startOfDay(for: now)).day ?? 0
        return days + 1
    }

    // يوم الدخل داخل شهر معيّن (لو الشهر أقصر، ناخذ آخر يوم فيه، مثل ٣١ ← ٢٨ فبراير)
    private static func payday(_ day: Int, inMonthOf date: Date, calendar: Calendar) -> Date {
        let range = calendar.range(of: .day, in: .month, for: date) ?? 1..<29
        var comps = calendar.dateComponents([.year, .month], from: date)
        comps.day = min(day, range.upperBound - 1)
        return calendar.date(from: comps) ?? date
    }
}
