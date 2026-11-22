import SwiftUI
import SwiftData
import UIKit


// MARK: - HistoryTheme
// كل الألوان تأتي من ملف colors (الفريق). الألوان الجديدة تبدأ بكلمة history
enum HistoryTheme {
    static let background  = Color.appBackground
    static let primary     = Color.appPrimary
    static let tagBg       = Color.appAccent            // الأخضر الفسفوري
    static let secondary   = Color.appSecondaryText     // لون الوقت
    static let card        = Color.white

    static let cardStroke  = Color.historyCardStroke
    static let divider     = Color.historyDivider
    static let fieldLine   = Color.historyFieldLine
    static let accent      = Color.historyGreen         // أخضر الأيقونات
    static let inputGray   = Color(red: 107 / 255, green: 108 / 255, blue: 108 / 255)  // رمادي قيم الإدخال
    static let negative    = Color.historyNegative      // أحمر المبالغ
    static let tabSelected = Color.historyTabSelected
    static let cancelBg    = Color.historyCancelBg
}

// MARK: - Formatting (أرقام عربية + تقويم ميلادي ثابت)
enum Fmt {
    static let cal = Calendar(identifier: .gregorian)

    static let months = ["يناير", "فبراير", "مارس", "أبريل", "مايو", "يونيو",
                         "يوليو", "أغسطس", "سبتمبر", "أكتوبر", "نوفمبر", "ديسمبر"]

    private static let toArabic: [Character: Character] = [
        "0": "٠", "1": "١", "2": "٢", "3": "٣", "4": "٤",
        "5": "٥", "6": "٦", "7": "٧", "8": "٨", "9": "٩"
    ]
    private static let toLatin: [Character: Character] = [
        "٠": "0", "١": "1", "٢": "2", "٣": "3", "٤": "4",
        "٥": "5", "٦": "6", "٧": "7", "٨": "8", "٩": "9",
        "٫": ".", ",": ".", "،": "."
    ]

    static func digits(_ s: String) -> String {
        String(s.map { toArabic[$0] ?? $0 })
    }

    /// للإدخال: يحوّل الأرقام الإنجليزية لعربية والفاصلة العشرية لـ "٫"
    static func arabicInput(_ s: String) -> String {
        String(s.map { ch -> Character in
            if ch == "." || ch == "," { return "٫" }
            return toArabic[ch] ?? ch
        })
    }

    static func time(_ d: Date) -> String {
        let c = cal.dateComponents([.hour, .minute], from: d)
        let h = c.hour ?? 0, m = c.minute ?? 0
        let h12 = (h % 12 == 0) ? 12 : h % 12
        return digits(String(format: "%d:%02d", h12, m)) + (h < 12 ? " ص" : " م")
    }

    static func dayMonth(_ d: Date) -> String {
        let c = cal.dateComponents([.day, .month], from: d)
        return digits("\(c.day ?? 1)") + " " + months[(c.month ?? 1) - 1]
    }

    static func fullDate(_ d: Date) -> String {
        dayMonth(d) + " " + digits("\(cal.component(.year, from: d))")
    }

    static func dayTitle(_ day: Date) -> String {
        let today = cal.startOfDay(for: Date())
        let yesterday = cal.date(byAdding: .day, value: -1, to: today)!
        let prefix: String
        if day == today { prefix = "اليوم, " }
        else if day == yesterday { prefix = "الأمس, " }
        else { prefix = "" }
        return prefix + dayMonth(day)
    }

    static func amount(_ v: Double) -> String {
        let s = v.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(v)) : String(format: "%.2f", v)
        return digits(s).replacingOccurrences(of: ".", with: "٫")
    }

    static func parse(_ s: String) -> Double? {
        let latin = String(s.map { toLatin[$0] ?? $0 })
        return Double(latin.trimmingCharacters(in: .whitespaces))
    }
}

// MARK: - Model
struct PaymentItem: Identifiable {
    var id: AnyHashable = UUID()
    let title: String
    let tag: String        // سحب نقدي / كاش / تحويل ...
    let date: Date         // التاريخ + الوقت
    let amount: String     // الرقم فقط، تتم إضافة علامة (-) تلقائياً

    var time: String { Fmt.time(date) }
}

extension PaymentItem {
    // تحويل المصروف المحفوظ لشكل الصف في السجل
    init(expense: Expense) {
        self.init(
            id: expense.persistentModelID,
            title: expense.merchant,
            tag: expense.method.isEmpty ? expense.category : expense.method,
            date: expense.date,
            amount: Fmt.amount(expense.amount)
        )
    }
}

struct TransactionGroup: Identifiable {
    let id: Date
    let title: String
    let items: [PaymentItem]
    let showsAddButton: Bool
}


// MARK: - Screen
struct HistoryScreen: View {
    @State private var selectedTab = 2   // السجل
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Environment(\.modelContext) private var modelContext
    @State private var showAdd = false
    @State private var editingExpense: Expense?

    private func expense(for id: AnyHashable) -> Expense? {
        expenses.first { AnyHashable($0.persistentModelID) == id }
    }

    private func delete(_ id: AnyHashable) {
        guard let expense = expense(for: id) else { return }
        modelContext.delete(expense)
        try? modelContext.save()
    }

    private var transactions: [PaymentItem] { expenses.map { PaymentItem(expense: $0) } }

    /// false (الافتراضي): الشريط السفلي يأتي من ContentView الخاص بالفريق
    /// true: يعرض شريطه الخاص (للتجربة المنفردة فقط)
    var showsBottomBar: Bool = false

    init(showsBottomBar: Bool = false) {
        self.showsBottomBar = showsBottomBar
    }

    // التجميع حسب اليوم، الأحدث أولاً (ويظهر "اليوم" دائماً مع الزر)
    private var groups: [TransactionGroup] {
        let today = Fmt.cal.startOfDay(for: Date())
        let grouped = Dictionary(grouping: transactions) { Fmt.cal.startOfDay(for: $0.date) }
        let days = Set(grouped.keys).union([today]).sorted(by: >)
        return days.map { day in
            TransactionGroup(
                id: day,
                title: Fmt.dayTitle(day),
                items: (grouped[day] ?? []).sorted { $0.date > $1.date },
                showsAddButton: day == today
            )
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            AppGradientBackground()

            ScrollView {
                VStack(spacing: 44) {
                    ForEach(groups) { group in
                        GroupSection(
                            group: group,
                            onAdd: { showAdd = true },
                            onEdit: { editingExpense = expense(for: $0) },
                            onDelete: { delete($0) }
                        )
                    }
                }
                .padding(.leading, 32)    // يمين (RTL)
                .padding(.trailing, 26)   // يسار (RTL)
                .padding(.top, 56)
                .padding(.bottom, 120)
            }

            if showsBottomBar {
                BottomBar(selected: $selectedTab)
                    .padding(.horizontal, 22)
                    .padding(.bottom, 8)
            }
        }
        // ضباب (بلر) على الصفحة الخلفية عند ظهور البوب اب
        .blur(radius: (showAdd || editingExpense != nil) ? 10 : 0)
        .overlay {
            if showAdd || editingExpense != nil {
                ZStack {
                    Color.white.opacity(0.25)
                        .ignoresSafeArea()
                        .onTapGesture { closePopup() }

                    AddPaymentView(editing: editingExpense, onClose: closePopup)
                        .id(editingExpense?.persistentModelID)
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: showAdd)
        .animation(.easeInOut(duration: 0.2), value: editingExpense != nil)
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
    }

    private func closePopup() {
        showAdd = false
        editingExpense = nil
    }
}

// MARK: - Group
struct GroupSection: View {
    let group: TransactionGroup
    let onAdd: () -> Void
    var onEdit: (AnyHashable) -> Void = { _ in }
    var onDelete: (AnyHashable) -> Void = { _ in }

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text(group.title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(HistoryTheme.primary)

                Spacer()

                if group.showsAddButton {
                    Button(action: onAdd) {
                        HStack(spacing: 10) {
                            Text("مدفوعات إضافية")
                                .font(.system(size: 15, weight: .semibold))
                            Image(systemName: "plus")
                                .font(.system(size: 15, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .frame(height: 44)
                        .background(HistoryTheme.primary)
                        .clipShape(Capsule())
                    }
                }
            }

            if !group.items.isEmpty {
                VStack(spacing: 0) {
                    ForEach(Array(group.items.enumerated()), id: \.element.id) { index, item in
                        TransactionRow(item: item)
                            .contentShape(Rectangle())
                            // ضغطة مطوّلة: تعديل أو حذف
                            .contextMenu {
                                Button {
                                    onEdit(item.id)
                                } label: {
                                    Label("تعديل", systemImage: "pencil")
                                }
                                Button(role: .destructive) {
                                    onDelete(item.id)
                                } label: {
                                    Label("حذف", systemImage: "trash")
                                }
                            }
                        if index < group.items.count - 1 {
                            Rectangle()
                                .fill(HistoryTheme.divider)
                                .frame(height: 1)
                        }
                    }
                }
                .background(HistoryTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(HistoryTheme.cardStroke, lineWidth: 1)
                )
            }
        }
    }
}

// MARK: - Row
struct TransactionRow: View {
    let item: PaymentItem

    var body: some View {
        HStack(alignment: .center) {
            // يمين: العنوان ثم (الوسم + الوقت)
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(HistoryTheme.primary)

                HStack(spacing: 6) {
                    Text(item.tag)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(HistoryTheme.primary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 1.5)
                        .background(HistoryTheme.tagBg)
                        .clipShape(Capsule())

                    Text(item.time)
                        .font(.system(size: 12))
                        .foregroundColor(HistoryTheme.secondary)
                }
            }

            Spacer()

            // يسار: المبلغ (الإشارة على يمين الرقم)
            HStack(spacing: 5) {
                Text("-")
                Text(item.amount)
                RiyalSymbol(size: 15)   // رمز الريال بجانب المبلغ
            }
            .font(.system(size: 20, weight: .bold))
            .foregroundColor(HistoryTheme.negative)
        }
        .padding(.vertical, 6)
        .padding(.leading, 13)
        .padding(.trailing, 21)
    }
}

// MARK: - رمز الريال السعودي (الرمز الرسمي، مرسوم بالكود بدون Assets)
struct RiyalShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 699.62, y: 1113.02))
        p.addLine(to: CGPoint(x: 699.62, y: 1113.02))
        p.addCurve(to: CGPoint(x: 661.22, y: 1256.39),
                   control1: CGPoint(x: 679.56, y: 1157.5),
                   control2: CGPoint(x: 666.3, y: 1205.77))
        p.addLine(to: CGPoint(x: 1085.73, y: 1166.15))
        p.addCurve(to: CGPoint(x: 1124.13, y: 1022.78),
                   control1: CGPoint(x: 1105.79, y: 1121.68),
                   control2: CGPoint(x: 1119.04, y: 1073.4))
        p.addLine(to: CGPoint(x: 699.62, y: 1113.02))
        p.closeSubpath()
        p.move(to: CGPoint(x: 1085.73, y: 895.8))
        p.addCurve(to: CGPoint(x: 1124.13, y: 752.43),
                   control1: CGPoint(x: 1105.79, y: 851.33),
                   control2: CGPoint(x: 1119.05, y: 803.05))
        p.addLine(to: CGPoint(x: 793.45, y: 822.76))
        p.addLine(to: CGPoint(x: 793.45, y: 687.56))
        p.addLine(to: CGPoint(x: 1085.72, y: 625.45))
        p.addCurve(to: CGPoint(x: 1124.12, y: 482.08),
                   control1: CGPoint(x: 1105.78, y: 580.98),
                   control2: CGPoint(x: 1119.04, y: 532.7))
        p.addLine(to: CGPoint(x: 793.44, y: 552.35))
        p.addLine(to: CGPoint(x: 793.44, y: 66.13))
        p.addCurve(to: CGPoint(x: 661.19, y: 177.12),
                   control1: CGPoint(x: 742.77, y: 94.58),
                   control2: CGPoint(x: 697.77, y: 132.45))
        p.addLine(to: CGPoint(x: 661.19, y: 580.47))
        p.addLine(to: CGPoint(x: 528.94, y: 608.58))
        p.addLine(to: CGPoint(x: 528.94, y: 0))
        p.addCurve(to: CGPoint(x: 396.69, y: 110.99),
                   control1: CGPoint(x: 478.27, y: 28.44),
                   control2: CGPoint(x: 433.27, y: 66.32))
        p.addLine(to: CGPoint(x: 396.69, y: 636.68))
        p.addLine(to: CGPoint(x: 100.78, y: 699.56))
        p.addCurve(to: CGPoint(x: 62.36, y: 842.93),
                   control1: CGPoint(x: 80.72, y: 744.03),
                   control2: CGPoint(x: 67.45, y: 792.31))
        p.addLine(to: CGPoint(x: 396.69, y: 771.88))
        p.addLine(to: CGPoint(x: 396.69, y: 942.14))
        p.addLine(to: CGPoint(x: 38.39, y: 1018.28))
        p.addCurve(to: CGPoint(x: -0.01, y: 1161.65),
                   control1: CGPoint(x: 18.33, y: 1062.75),
                   control2: CGPoint(x: 5.07, y: 1111.03))
        p.addLine(to: CGPoint(x: 375.03, y: 1081.95))
        p.addCurve(to: CGPoint(x: 448.86, y: 1032.71),
                   control1: CGPoint(x: 405.56, y: 1075.6),
                   control2: CGPoint(x: 431.8, y: 1057.55))
        p.addLine(to: CGPoint(x: 517.64, y: 930.74))
        p.addLine(to: CGPoint(x: 517.64, y: 930.72))
        p.addCurve(to: CGPoint(x: 528.94, y: 893.75),
                   control1: CGPoint(x: 524.78, y: 920.17),
                   control2: CGPoint(x: 528.94, y: 907.45))
        p.addLine(to: CGPoint(x: 528.94, y: 743.77))
        p.addLine(to: CGPoint(x: 661.19, y: 715.66))
        p.addLine(to: CGPoint(x: 661.19, y: 986.06))
        p.addLine(to: CGPoint(x: 1085.72, y: 895.78))
        p.closeSubpath()

        // تكبير الرمز ليناسب المساحة مع الحفاظ على النسبة
        let w = 1124.14, h = 1256.39
        let s = min(rect.width / w, rect.height / h)
        return p
            .applying(CGAffineTransform(scaleX: s, y: s))
            .offsetBy(dx: rect.minX, dy: rect.minY)
    }
}

struct RiyalSymbol: View {
    var size: CGFloat = 15   // الارتفاع

    var body: some View {
        if UIImage(named: "SaudiRiyal") != nil {
            // صورة الريال الموجودة في Assets، بلون المبلغ المحيط
            Image("SaudiRiyal")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(height: size)
        } else {
            // احتياط: الرمز مرسوم بالكود إذا لم توجد الصورة
            RiyalShape()
                .fill()
                .aspectRatio(1124.14 / 1256.39, contentMode: .fit)
                .frame(height: size)
        }
    }
}

// MARK: - Bottom bar
struct BottomBar: View {
    @Binding var selected: Int

    // الترتيب في RTL: الأول يمين
    private let tabs: [(icon: String, title: String)] = [
        ("house.fill", "الرئيسية"),
        ("target", "الأهداف"),
        ("clock.arrow.circlepath", "السجل")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs.indices, id: \.self) { i in
                Button {
                    selected = i
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tabs[i].icon)
                            .font(.system(size: 24, weight: .semibold))
                        Text(tabs[i].title)
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(selected == i ? Color(hex: "111111") : HistoryTheme.primary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(selected == i ? HistoryTheme.tabSelected : Color.clear)
                    .clipShape(Capsule())
                }
            }
        }
        .padding(4)
        .background(
            Capsule().fill(
                LinearGradient(
                    colors: [Color(hex: "EDEDEB"), Color.white, Color(hex: "F2F2F0")],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
        )
        .overlay(Capsule().stroke(HistoryTheme.cardStroke, lineWidth: 1))
    }
}

#Preview {
    HistoryScreen(showsBottomBar: true)
        .modelContainer(for: Expense.self, inMemory: true)
}


enum PaymentMethod: String, CaseIterable, Identifiable {
    case cash, transfer
    var id: String { rawValue }
    var title: String { self == .cash ? "كاش" : "تحويل" }
}

enum PickerKind: Identifiable {
    case date, time
    var id: Self { self }
}

// MARK: - Add payment screen
struct AddPaymentView: View {
    /// لو فيه مصروف هنا نعدّله، ولو nil نضيف مصروف جديد
    var editing: Expense? = nil
    let onClose: () -> Void

    @Environment(\.modelContext) private var modelContext

    @State private var date: Date?
    @State private var time: Date?
    @State private var details = ""
    @State private var method: PaymentMethod = .cash
    @State private var amountText = ""

    @State private var activePicker: PickerKind?
    @State private var tempDate = Date()

    private var amountValue: Double? { Fmt.parse(amountText) }
    private var isValid: Bool {
        date != nil && time != nil && (amountValue ?? 0) > 0
    }

    var body: some View {
        // بوب اب: بدون خلفية، الخلفية المعتمة تأتي من الشاشة الرئيسية
        GeometryReader { geo in
            ScrollView {
                card
                    .shadow(color: .black.opacity(0.12), radius: 20, y: 8)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 24)
                    .frame(maxWidth: .infinity, minHeight: geo.size.height)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .sheet(item: $activePicker) { kind in
            pickerSheet(kind)
        }
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
        .onAppear(perform: fillFromEditing)
    }

    // في وضع التعديل نعبّي الحقول ببيانات المصروف
    private func fillFromEditing() {
        guard let expense = editing else { return }
        date = expense.date
        time = expense.date
        details = expense.merchant
        method = PaymentMethod.allCases.first { $0.title == expense.method } ?? .cash
        amountText = Fmt.amount(expense.amount)
    }

    // MARK: Card
    private var card: some View {
        VStack(alignment: .leading, spacing: 26) {

            VStack(alignment: .leading, spacing: 8) {
                Text(editing == nil ? "المدفوعات الإضافية" : "تعديل المصروف")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(HistoryTheme.primary)

                Text(editing == nil ? "أضف المدفوعات الإضافية مثل الكاش والتحويل" : "عدّل بيانات المصروف واحفظ التغييرات")
                    .font(.system(size: 16))
                    .foregroundColor(HistoryTheme.primary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // تفاصيل الفاتورة
            FormField(label: "تفاصيل الفاتورة") {
                RightTextField(text: $details, placeholder: "اكتب تفاصيل الفاتورة")
            }

            // كاش / تحويل
            VStack(alignment: .leading, spacing: 12) {
                Text("طريقة الدفع")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(HistoryTheme.primary)

                HStack(spacing: 10) {
                    ForEach(PaymentMethod.allCases) { m in
                        Button { method = m } label: {
                            Text(m.title)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(method == m ? .white : HistoryTheme.primary)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 8)
                                .background(method == m ? HistoryTheme.primary : HistoryTheme.cancelBg)
                                .clipShape(Capsule())
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // تاريخ الفاتورة
            FormField(label: "تاريخ الفاتورة") {
                Button {
                    tempDate = date ?? Date()
                    activePicker = .date
                } label: {
                    HStack {
                        Text(date.map { Fmt.fullDate($0) } ?? "اختر اليوم")
                            .foregroundColor(HistoryTheme.inputGray)
                        Spacer()
                        Image(systemName: "calendar")
                            .font(.system(size: 18))
                            .foregroundColor(HistoryTheme.accent)
                    }
                }
            }

            // وقت الفاتورة
            FormField(label: "وقت الفاتورة") {
                Button {
                    tempDate = time ?? Date()
                    activePicker = .time
                } label: {
                    HStack {
                        Text(time.map { Fmt.time($0) } ?? "اختر الوقت")
                            .foregroundColor(HistoryTheme.inputGray)
                        Spacer()
                        Image(systemName: "clock")
                            .font(.system(size: 18))
                            .foregroundColor(HistoryTheme.accent)
                    }
                }
            }

            // المبلغ
            FormField(label: "المبلغ") {
                RightTextField(text: $amountText, placeholder: "أدخل المبلغ", keyboard: .decimalPad)
                    .arabicDigits($amountText)
            }

            // الأزرار
            VStack(spacing: 16) {
                Button(action: save) {
                    Text(editing == nil ? "إضافة" : "حفظ")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 49)
                        .background(HistoryTheme.primary)
                        .clipShape(Capsule())
                }
                .disabled(!isValid)
                .opacity(isValid ? 1 : 0.5)

                Button { onClose() } label: {
                    Text("إلغاء")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 49)
                        .background(HistoryTheme.cancelBg)
                        .clipShape(Capsule())
                }
            }
            .padding(.top, 8)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 28)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 30))
    }

    // MARK: Picker sheet
    @ViewBuilder
    private func pickerSheet(_ kind: PickerKind) -> some View {
        VStack(spacing: 12) {
            if kind == .date {
                DatePicker("", selection: $tempDate, in: ...Date(), displayedComponents: .date)
                    .datePickerStyle(.graphical)
            } else {
                DatePicker("", selection: $tempDate, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
            }

            Button {
                if kind == .date { date = tempDate } else { time = tempDate }
                activePicker = nil
            } label: {
                Text("تم")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 49)
                    .background(HistoryTheme.primary)
                    .clipShape(Capsule())
            }
        }
        .labelsHidden()
        .padding(20)
        .tint(HistoryTheme.primary)
        .presentationDetents(kind == .date
                             ? Set([PresentationDetent.large])
                             : Set([PresentationDetent.medium]))
        .environment(\.calendar, Fmt.cal)
        .environment(\.locale, Locale(identifier: "ar"))
        .environment(\.layoutDirection, .rightToLeft)
    }

    // MARK: Save
    private func save() {
        guard let day = date, let t = time, let value = amountValue, value > 0 else { return }

        let hm = Fmt.cal.dateComponents([.hour, .minute], from: t)
        let full = Fmt.cal.date(bySettingHour: hm.hour ?? 0,
                                minute: hm.minute ?? 0,
                                second: 0,
                                of: day) ?? day

        let trimmed = details.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = trimmed.isEmpty ? "مدفوعات إضافية" : trimmed

        if let expense = editing {
            // تعديل مصروف موجود (من الـ Shortcut أو يدوي)
            expense.amount = value
            expense.merchant = title
            expense.date = full
            expense.category = SpendingCategory.guess(from: title).rawValue
            // نحفظ طريقة الدفع فقط لو كان يدوي أصلاً أو المستخدم غيّرها
            if !expense.method.isEmpty || method != .cash {
                expense.method = method.title
            }
        } else {
            // نحفظه في نفس قاعدة البيانات اللي يكتب فيها الـ Shortcut
            modelContext.insert(Expense(
                amount: value,
                merchant: title,
                date: full,
                category: SpendingCategory.guess(from: title).rawValue,
                method: method.title
            ))
        }
        try? modelContext.save()
        onClose()
    }
}

// MARK: - Field (عنوان + خط + قيمة)
struct FormField<Content: View>: View {
    let label: String
    let content: Content

    init(label: String, @ViewBuilder content: () -> Content) {
        self.label = label
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(HistoryTheme.primary)

            Rectangle()
                .fill(HistoryTheme.fieldLine)
                .frame(height: 1)
                .padding(.top, 14)
                .padding(.leading, 14)   // يمين (RTL)

            content
                .font(.system(size: 14))
                .padding(.top, 14)
                .padding(.leading, 14)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    ZStack {
        HistoryTheme.background.ignoresSafeArea()
        Color.black.opacity(0.35).ignoresSafeArea()
        AddPaymentView(onClose: {})
    }
    .modelContainer(for: Expense.self, inMemory: true)
}


// MARK: - حقل كتابة محاذى لليمين دائماً (UITextField بمحاذاة صريحة)
struct RightTextField: UIViewRepresentable {
    @Binding var text: String
    var placeholder: String
    var keyboard: UIKeyboardType = .default

    func makeUIView(context: Context) -> UITextField {
        let tf = UITextField()
        let font = UIFont.systemFont(ofSize: 14)
        tf.font = font
        tf.textColor = UIColor(HistoryTheme.primary)
        tf.textAlignment = .right
        tf.semanticContentAttribute = .forceRightToLeft
        tf.keyboardType = keyboard
        tf.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: UIColor(HistoryTheme.inputGray), .font: font]
        )
        tf.delegate = context.coordinator
        tf.addTarget(context.coordinator, action: #selector(Coordinator.changed(_:)), for: .editingChanged)
        tf.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return tf
    }

    func updateUIView(_ tf: UITextField, context: Context) {
        if tf.text != text { tf.text = text }
    }

    func makeCoordinator() -> Coordinator { Coordinator(text: $text) }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var text: Binding<String>
        init(text: Binding<String>) { self.text = text }
        @objc func changed(_ tf: UITextField) { text.wrappedValue = tf.text ?? "" }
        func textFieldShouldReturn(_ tf: UITextField) -> Bool { tf.resignFirstResponder() }
    }
}

