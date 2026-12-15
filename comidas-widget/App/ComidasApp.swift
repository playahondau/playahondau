import SwiftUI
import UserNotifications
import WidgetKit

@main
struct ComidasApp: App {
    var body: some Scene {
        WindowGroup { ContentView().task { await Notifier.schedule() } }
    }
}

enum Notifier {
    static let mensajes = [
        "¡Buen día! Arrancá con un buen desayuno ☀️",
        "Pará un rato y almorzá tranquilo 🍽️",
        "Se viene la merienda, ¡a recargar energía! ☕️",
        "Cerrá el día con una buena cena 🌙",
    ]

    static func schedule() async {
        let c = UNUserNotificationCenter.current()
        guard (try? await c.requestAuthorization(options: [.alert, .sound, .badge])) == true else { return }
        c.removeAllPendingNotificationRequests()
        for m in Meal.all {
            let content = UNMutableNotificationContent()
            content.title = "Hora de \(m.verb) · \(m.timeText)"
            content.body = mensajes[m.id]
            content.sound = .default
            var comps = DateComponents(); comps.hour = m.hour; comps.minute = m.minute
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            try? await c.add(UNNotificationRequest(identifier: "meal-\(m.id)", content: content, trigger: trigger))
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
}

struct ContentView: View {
    var body: some View {
        let n = Meal.next(after: Date())
        ZStack {
            n.meal.gradient.ignoresSafeArea()
            VStack(spacing: 22) {
                Image(systemName: n.meal.symbol).font(.system(size: 64)).symbolRenderingMode(.hierarchical)
                Text("Próxima: \(n.meal.name)").font(.system(size: 30, weight: .heavy, design: .rounded))
                VStack(spacing: 10) {
                    ForEach(Meal.all) { m in
                        HStack {
                            Image(systemName: m.symbol).frame(width: 28)
                            Text(m.name)
                            Spacer()
                            Text(m.timeText).monospacedDigit()
                        }
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .padding(.horizontal, 18).padding(.vertical, 12)
                        .background(.white.opacity(m.id == n.meal.id ? 0.28 : 0.12), in: Capsule())
                    }
                }
                .frame(maxWidth: 340)
                Text("Recordatorios activos todos los días").font(.footnote).opacity(0.8)
            }
            .foregroundStyle(.white).padding()
        }
    }
}
