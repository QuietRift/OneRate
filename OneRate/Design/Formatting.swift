import Foundation

enum Money {
    /// The phone's currency, e.g. "USD".
    static let code = Locale.current.currency?.identifier ?? "USD"
}

extension Decimal {
    /// 1234.5 → "$1,234.50"
    var currency: String {
        formatted(.currency(code: Money.code))
    }
}

extension Date {
    /// Nov 28, 2026
    var shortDate: String {
        formatted(date: .abbreviated, time: .omitted)
    }
}
