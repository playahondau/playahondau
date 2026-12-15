import SwiftUI

/// Modelo compartido entre la app y el widget.
struct Meal: Identifiable {
    let id: Int
    let name: String
    let verb: String      // "Hora de ..."
    let symbol: String    // SF Symbol
    let hour: Int
    let minute: Int
    let colors: [Color]

    var timeText: String { String(format: "%02d:%02d", hour, minute) }

    static let all: [Meal] = [
        Meal(id: 0, name: "Desayuno", verb: "desayunar", symbol: "sunrise.fill", hour: 8, minute: 0,
             colors: [Color(red: 1.00, green: 0.62, blue: 0.35), Color(red: 0.93, green: 0.36, blue: 0.45)]),
        Meal(id: 1, name: "Almuerzo", verb: "almorzar", symbol: "sun.max.fill", hour: 12, minute: 30,
             colors: [Color(red: 0.99, green: 0.80, blue: 0.25), Color(red: 0.96, green: 0.52, blue: 0.20)]),
        Meal(id: 2, name: "Merienda", verb: "merendar", symbol: "cup.and.saucer.fill", hour: 16, minute: 30,
             colors: [Color(red: 0.72, green: 0.45, blue: 0.95), Color(red: 0.36, green: 0.35, blue: 0.85)]),
        Meal(id: 3, name: "Cena", verb: "cenar", symbol: "moon.stars.fill", hour: 21, minute: 0,
             colors: [Color(red: 0.20, green: 0.30, blue: 0.70), Color(red: 0.07, green: 0.09, blue: 0.28)]),
    ]

    func date(on day: Date) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: day)!
    }

    /// Próxima comida estrictamente posterior a `now`.
    static func next(after now: Date) -> (meal: Meal, date: Date) {
        for m in all { let d = m.date(on: now); if d > now { return (m, d) } }
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: now)!
        return (all[0], all[0].date(on: tomorrow))
    }

    /// Comida "en curso": la que empezó hace menos de 30 min.
    static func current(at now: Date) -> Meal? {
        all.first { let d = $0.date(on: now); return now >= d && now < d.addingTimeInterval(30 * 60) }
    }
}

extension Meal {
    var gradient: LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}
