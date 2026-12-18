import Foundation

/// Formatters are expensive to create, so each one is made once and shared.
enum Formatters {

    static let displayDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    private static let decimal: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    private static let isoWithFraction: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let iso = ISO8601DateFormatter()

    /// The API sends dates both with and without fractional seconds, so both are tried.
    static func date(fromISO8601 string: String) -> Date? {
        isoWithFraction.date(from: string) ?? iso.date(from: string)
    }

    static func number(_ value: Double) -> String {
        decimal.string(from: NSNumber(value: value)) ?? String(value)
    }
}
