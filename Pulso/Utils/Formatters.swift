import Foundation

enum Formatters {
    static let locale = Locale(identifier: "es_MX")

    private static let shortDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.setLocalizedDateFormatFromTemplate("d MMM yyyy")
        return formatter
    }()

    private static let longDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateStyle = .full
        formatter.timeStyle = .short
        return formatter
    }()

    private static let monthYearFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.setLocalizedDateFormatFromTemplate("MMMM yyyy")
        return formatter
    }()

    static func date(_ date: Date) -> String {
        shortDateFormatter.string(from: date)
    }

    static func longDate(_ date: Date) -> String {
        longDateFormatter.string(from: date).capitalizedFirstLetter
    }

    static func monthYear(_ date: Date) -> String {
        monthYearFormatter.string(from: date)
    }

    static func relativeDay(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return "Hoy" }
        if calendar.isDateInYesterday(date) { return "Ayer" }
        return Formatters.date(date)
    }

    static func km(_ value: Double) -> String {
        String(format: "%.1f", value)
    }

    static func duration(_ minutes: Int) -> String {
        let hours = minutes / 60
        let remainder = minutes % 60
        if hours == 0 { return "\(remainder) min" }
        return String(format: "%dh %02dm", hours, remainder)
    }

    static func pace(_ minPerKm: Double) -> String {
        guard minPerKm.isFinite, minPerKm > 0 else { return "--" }
        let totalSeconds = Int((minPerKm * 60).rounded())
        return String(format: "%d'%02d\"", totalSeconds / 60, totalSeconds % 60)
    }

    static func speed(_ kmh: Double) -> String {
        guard kmh.isFinite, kmh > 0 else { return "--" }
        return String(format: "%.1f km/h", kmh)
    }
}

private extension String {
    var capitalizedFirstLetter: String {
        prefix(1).uppercased() + dropFirst()
    }
}
