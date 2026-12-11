import Foundation

struct Activity: Identifiable, Hashable {
    let id: String
    let title: String
    let distanceKm: Double
    let durationMinutes: Int
    let date: Date

    var paceMinPerKm: Double {
        distanceKm > 0 ? Double(durationMinutes) / distanceKm : 0
    }

    var speedKmh: Double {
        durationMinutes > 0 ? distanceKm / (Double(durationMinutes) / 60) : 0
    }
}

enum ActivityFilter: String, CaseIterable, Identifiable {
    case all
    case week
    case month

    var id: String { rawValue }

    var label: String {
        switch self {
        case .all: "Todas"
        case .week: "7 días"
        case .month: "30 días"
        }
    }

    func includes(_ date: Date, now: Date) -> Bool {
        let elapsed = now.timeIntervalSince(date)
        switch self {
        case .all: return true
        case .week: return elapsed < 7 * 86_400
        case .month: return elapsed < 30 * 86_400
        }
    }
}

extension Array where Element == Activity {
    var totalKm: Double { reduce(0) { $0 + $1.distanceKm } }

    var totalMinutes: Int { reduce(0) { $0 + $1.durationMinutes } }

    var averagePace: Double {
        let km = totalKm
        return km > 0 ? Double(totalMinutes) / km : 0
    }
}
