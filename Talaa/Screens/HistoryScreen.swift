import SwiftUI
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
    static let accent      = Color(hex: "6B6C6C")        // لون الحقول والأيقونات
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
    let id = UUID()
    let title: String
    let tag: String        // سحب نقدي / كاش / تحويل ...
    let date: Date         // التاريخ + الوقت
    let amount: String     // الرقم فقط، تتم إضافة علامة (-) تلقائياً

    var time: String { Fmt.time(date) }
}

struct TransactionGroup: Identifiable {
    let id: Date
    let title: String
    let items: [PaymentItem]
    let showsAddButton: Bool
}

enum Sample {
    static func make() -> [PaymentItem] {
        func at(_ daysAgo: Int, _ h: Int, _ m: Int) -> Date {
            let d = Fmt.cal.date(byAdding: .day, value: -daysAgo, to: Date())!
            return Fmt.cal.date(bySettingHour: h, minute: m, second: 0, of: d)!
        }
        return [
            PaymentItem(title: "سحب نقدي - مصروف الراجحي", tag: "سحب نقدي", date: at(0, 22, 45), amount: "٥٠"),
            PaymentItem(title: "أسواق التميمي", tag: "بقالة ومؤن", date: at(0, 15, 25), amount: "٢٨"),
            PaymentItem(title: "إكسير البن", tag: "سحب نقدي", date: at(1, 22, 45), amount: "٣٨"),
            PaymentItem(title: "أسواق التميمي", tag: "بقالة ومؤن", date: at(1, 15, 25), amount: "٦٨٠")
        ]
    }
}


// MARK: - Screen
struct HistoryScreen: View {
    @State private var selectedTab = 2   // السجل
    @State private var transactions: [PaymentItem] = Sample.make()
    @State private var showAdd = false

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
            HistoryTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 44) {
                    ForEach(groups) { group in
                        GroupSection(group: group) { showAdd = true }
                    }
                }
                .padding(.leading, 32)    // يمين (RTL)
                .padding(.trailing, 26)   // يسار (RTL)
                .padding(.top, 56)
                .padding(.bottom, 120)
            }

            BottomBar(selected: $selectedTab)
                .padding(.horizontal, 22)
                .padding(.bottom, 8)
        }
        .blur(radius: showAdd ? 10:0)
        .overlay {
            if showAdd {
                ZStack {
                    Color.black.opacity(0.25)
                        .ignoresSafeArea()
                        .onTapGesture { showAdd = false }

                    AddPaymentView(
                        onSave: { transactions.append($0) },
                        onClose: { showAdd = false }
                    )
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: showAdd)
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
    }
}

// MARK: - Group
struct GroupSection: View {
    let group: TransactionGroup
    let onAdd: () -> Void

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
                        .padding(.vertical, 5)
                        .background(HistoryTheme.primary)
                        .clipShape(Capsule())
                    }
                }
            }

            if !group.items.isEmpty {
                VStack(spacing: 0) {
                    ForEach(Array(group.items.enumerated()), id: \.element.id) { index, item in
                        TransactionRow(item: item)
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
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(HistoryTheme.primary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 1.5)
                        .background(HistoryTheme.tagBg)
                        .clipShape(Capsule())

                    Text(item.time)
                        .font(.system(size: 11))
                        .foregroundColor(HistoryTheme.secondary)
                }
            }

            Spacer()

            // يسار: المبلغ (الإشارة على يمين الرقم)
            HStack(spacing: 6) {
                Text("-")
                Text(item.amount)
            }
            .font(.system(size: 20, weight: .bold))
            .foregroundColor(HistoryTheme.negative)
        }
        .padding(.vertical, 6)
        .padding(.leading, 13)
        .padding(.trailing, 21)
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
                            .font(.system(size: 11, weight: .semibold))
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
    HistoryScreen()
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
    let onSave: (PaymentItem) -> Void
    let onClose: () -> Void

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
    }

    // MARK: Card
    private var card: some View {
        VStack(alignment: .leading, spacing: 26) {

            VStack(alignment: .leading, spacing: 8) {
                Text("المدفوعات الإضافية")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(HistoryTheme.primary)

                Text("أضف المدفوعات الإضافية مثل الكاش والتحويل")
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
                        Spacer()
                        Image(systemName: "calendar")
                            .font(.system(size: 18))
                    }
                    .foregroundColor(HistoryTheme.accent)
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
                        Spacer()
                        Image(systemName: "clock")
                            .font(.system(size: 18))
                    }
                    .foregroundColor(HistoryTheme.accent)
                }
            }

            // المبلغ
            FormField(label: "المبلغ") {
                HStack {
                    RightTextField(text: $amountText, placeholder: "أدخل المبلغ", keyboard: .decimalPad)

                    Image("SaudiRiyal")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundColor(HistoryTheme.accent)
                        .accessibilityHidden(true)
                }
            }

            // الأزرار
            VStack(spacing: 16) {
                Button(action: save) {
                    Text("إضافة")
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

        let title = details.trimmingCharacters(in: .whitespacesAndNewlines)
        onSave(PaymentItem(
            title: title.isEmpty ? "مدفوعات إضافية" : title,
            tag: method.title,
            date: full,
            amount: Fmt.amount(value)
        ))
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
        AddPaymentView(onSave: { _ in }, onClose: {})
    }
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
        tf.textColor = UIColor(HistoryTheme.accent)
        tf.textAlignment = .right
        tf.semanticContentAttribute = .forceRightToLeft
        tf.keyboardType = keyboard
        tf.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: UIColor(HistoryTheme.accent), .font: font]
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

