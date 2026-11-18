import SwiftUI
import Charts   // يتطلب iOS 17 أو أحدث

// MARK: - Colors
extension Color {
    static let appBackground = Color(red: 0.969, green: 0.976, blue: 0.965)   // #F7F9F6
    static let darkGreen     = Color(red: 0.137, green: 0.267, blue: 0.169)   // #23442B
    static let foodOlive     = Color(red: 0.663, green: 0.710, blue: 0.455)   // #A9B574
    static let cardLight     = Color(red: 0.608, green: 0.757, blue: 0.553)   // #9BC18D
    static let shopBrown     = Color(red: 0.678, green: 0.498, blue: 0.369)   // #AD7F5E
    static let otherLime     = Color(red: 0.831, green: 0.976, blue: 0.333)   // #D4F955
}

// MARK: - Model
struct ExpenseCategory: Identifiable {
    let id = UUID()
    let name: String
    let amount: Double
    let color: Color
}

enum PeriodFilter: String, CaseIterable, Identifiable {
    case today = "اليوم"
    case week  = "اسبوع"
    case month = "شهر"
    var id: String { rawValue }
}

// MARK: - Main View
struct ExpenseGuideView: View {

    @State private var selectedPeriod: PeriodFilter = .today
    @State private var isCustomRange = false
    @State private var showRangeSheet = false
    @State private var startDate = Date()
    @State private var endDate = Date()
    @State private var selectedTab: Int = 0   // 0 = الرئيسة

    // ترتيب القطع في الدائرة (يبدأ من الأعلى باتجاه عقارب الساعة)
    private let chartData: [ExpenseCategory] = [
        .init(name: "المنزل",             amount: 1200, color: .darkGreen),
        .init(name: "اخرى",               amount: 500,  color: .otherLime),
        .init(name: "التسوق",             amount: 600,  color: .shopBrown),
        .init(name: "الاكل",              amount: 500,  color: .foodOlive),
        .init(name: "البطاقة الائتمانية", amount: 200,  color: .cardLight)
    ]

    // ترتيب القائمة كما في التصميم
    private var legendData: [ExpenseCategory] {
        ["المنزل", "الاكل", "البطاقة الائتمانية", "التسوق", "اخرى"].compactMap { n in
            chartData.first { $0.name == n }
        }
    }

    private var total: Double { chartData.reduce(0) { $0 + $1.amount } }
    private let operationsCount = 52

    var body: some View {
        VStack(spacing: 0) {
            header
            filterChips
            pieChart
            legend
            Spacer(minLength: 16)
            statCards
            tabBar
        }
        .background(Color.appBackground.ignoresSafeArea())
        .environment(\.layoutDirection, .rightToLeft)
    }

    // MARK: Header
    private var header: some View {
        HStack {
            Text("دليل المصروفات")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.16))
            Spacer()
            Button {
                // TODO: الإعدادات
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 24, weight: .regular))
                    .foregroundColor(.darkGreen)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
    }

    // MARK: Filter chips
    private var filterChips: some View {
        HStack(spacing: 12) {
            ForEach(PeriodFilter.allCases) { period in
                let isSelected = !isCustomRange && selectedPeriod == period
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedPeriod = period
                        isCustomRange = false
                    }
                } label: {
                    Text(period.rawValue)
                        .font(.system(size: 15, weight: .medium))
                        .lineLimit(1)
                        .foregroundColor(isSelected ? .white : .black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(
                            Capsule().fill(isSelected ? Color.darkGreen : Color.white)
                        )
                }
            }

            // زر تحديد المدة (يفتح الشيت)
            Button {
                showRangeSheet = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(isCustomRange ? .white : .darkGreen)
                    .frame(width: 44)
                    .padding(.vertical, 7)
                    .background(
                        Capsule().fill(isCustomRange ? Color.darkGreen : Color.white)
                    )
            }
        }
        .padding(.horizontal, 28)
        .padding(.top, 24)
        .sheet(isPresented: $showRangeSheet) {
            rangeSheet
                .presentationDetents([.medium])
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "ar"))
        }
    }

    // MARK: Range sheet
    private var rangeSheet: some View {
        VStack(spacing: 20) {
            Text("تحديد المدة")
                .font(.system(size: 20, weight: .bold))
                .padding(.top, 24)

            DatePicker("من", selection: $startDate, in: ...endDate, displayedComponents: .date)
            DatePicker("الى", selection: $endDate, in: startDate..., displayedComponents: .date)

            Spacer()

            Button {
                withAnimation(.easeInOut(duration: 0.2)) { isCustomRange = true }
                showRangeSheet = false
            } label: {
                Text("تطبيق")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(Color.darkGreen))
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
    }

    // MARK: Pie Chart
    private var pieChart: some View {
        Chart(chartData) { item in
            SectorMark(
                angle: .value("المبلغ", item.amount),
                angularInset: 1.5
            )
            .foregroundStyle(item.color)
        }
        .chartLegend(.hidden)
        .environment(\.layoutDirection, .leftToRight)   // يمنع قلب الدائرة بسبب RTL
        .frame(width: 190, height: 190)
        .padding(.top, 58)
    }

    // MARK: Legend
    private var legend: some View {
        VStack(spacing: 24) {
            ForEach(legendData) { item in
                HStack(spacing: 10) {
                    Circle().fill(item.color).frame(width: 13, height: 13)
                    Text(item.name)
                        .font(.system(size: 16))
                        .foregroundColor(.black.opacity(0.6))
                    Spacer()
                    Text(money(item.amount))
                        .font(.system(size: 14))
                        .foregroundColor(.black)
                }
            }
        }
        .padding(.leading, 48)     // اليمين في RTL
        .padding(.trailing, 72)    // اليسار في RTL
        .padding(.top, 28)
    }

    // MARK: Stat cards
    private var statCards: some View {
        HStack(spacing: 6) {
            // الإجمالي (يمين)
            VStack(alignment: .leading) {
                Text("اجمالي المصروفات:")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                HStack(spacing: 4) {
                    Text(money(total))
                        .font(.system(size: 28, weight: .bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    // رمز الريال الجديد. إذا ظهر مربع بدله استخدم Text("ر.س")
                    Text("\u{20C1}")
                        .font(.system(size: 20, weight: .bold))
                }
                .foregroundColor(.white)
            }
            .statCardStyle()

            // عدد العمليات (يسار)
            VStack(alignment: .leading) {
                Text("عدد العمليات:")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                HStack(spacing: 6) {
                    Text(arabicNumber(String(operationsCount)))
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)
                    Text("عملية مالية")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.4))
                }
            }
            .statCardStyle()
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 14)
    }

    // MARK: Tab bar
    private var tabBar: some View {
        HStack(spacing: 0) {
            tabItem(index: 0, title: "الرئيسة", icon: "house.fill")
            tabItem(index: 1, title: "الأهداف", icon: "target")
            tabItem(index: 2, title: "السجل",   icon: "clock.arrow.circlepath")
        }
        .padding(4)
        .background(
            Capsule()
                .fill(Color(white: 0.96))
                .overlay(Capsule().stroke(Color.black.opacity(0.06), lineWidth: 1))
                .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
        )
        .padding(.horizontal, 20)
        .padding(.bottom, 2)
    }

    private func tabItem(index: Int, title: String, icon: String) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) { selectedTab = index }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .semibold))
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundColor(.darkGreen)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                Capsule().fill(selectedTab == index ? Color.black.opacity(0.1) : .clear)
            )
        }
    }

    // MARK: Helpers
    private func money(_ value: Double) -> String {
        arabicNumber(String(format: "%.2f", value))
    }

    /// يحول الأرقام 0-9 إلى ٠-٩
    private func arabicNumber(_ text: String) -> String {
        let map: [Character: Character] = [
            "0": "٠", "1": "١", "2": "٢", "3": "٣", "4": "٤",
            "5": "٥", "6": "٦", "7": "٧", "8": "٨", "9": "٩"
        ]
        return String(text.map { map[$0] ?? $0 })
    }
}

// MARK: - Card style
private extension View {
    func statCardStyle() -> some View {
        self
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 82)
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 8).fill(Color.darkGreen)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8).stroke(Color.black.opacity(0.1), lineWidth: 1)
            )
    }
}

#Preview {
    ExpenseGuideView()
}
