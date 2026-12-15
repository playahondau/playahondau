import WidgetKit
import SwiftUI

struct MealEntry: TimelineEntry {
    let date: Date
    let meal: Meal
    let target: Date
    let isNow: Bool
}

struct Provider: TimelineProvider {
    func entry(at d: Date) -> MealEntry {
        if let m = Meal.current(at: d) { return MealEntry(date: d, meal: m, target: m.date(on: d), isNow: true) }
        let n = Meal.next(after: d)
        return MealEntry(date: d, meal: n.meal, target: n.date, isNow: false)
    }
    func placeholder(in context: Context) -> MealEntry { entry(at: Date()) }
    func getSnapshot(in context: Context, completion: @escaping (MealEntry) -> Void) { completion(entry(at: Date())) }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MealEntry>) -> Void) {
        let now = Date()
        let cal = Calendar.current
        var dates = [now]
        for offset in 0...1 {
            let day = cal.date(byAdding: .day, value: offset, to: now)!
            for m in Meal.all {
                let d = m.date(on: day)
                dates += [d, d.addingTimeInterval(30 * 60)]
            }
        }
        let entries = Set(dates.filter { $0 >= now }).sorted().map { entry(at: $0) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct ComidasView: View {
    @Environment(\.widgetFamily) var family
    let e: MealEntry

    var body: some View {
        switch family {
        #if os(iOS)
        case .accessoryInline:
            Label("\(e.meal.name) \(e.meal.timeText)", systemImage: e.meal.symbol)
        case .accessoryRectangular:
            VStack(alignment: .leading) {
                Label(e.meal.name, systemImage: e.meal.symbol).font(.headline)
                Text(e.isNow ? "¡Es hora de \(e.meal.verb)!" : "\(e.meal.timeText) · en \(Text(e.target, style: .relative))")
                    .font(.caption)
            }
        #endif
        case .systemMedium: medium
        default: small
        }
    }

    var small: some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: e.meal.symbol)
                .font(.system(size: 30, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
            Spacer(minLength: 0)
            Text(e.isNow ? "¡AHORA!" : "PRÓXIMA")
                .font(.system(size: 10, weight: .bold, design: .rounded)).tracking(1.5).opacity(0.75)
            Text(e.meal.name).font(.system(size: 24, weight: .heavy, design: .rounded))
            Text(e.meal.timeText).font(.system(size: 15, weight: .medium, design: .rounded).monospacedDigit()).opacity(0.9)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    var medium: some View {
        HStack(spacing: 14) {
            small.frame(maxWidth: .infinity)
            VStack(alignment: .leading, spacing: 7) {
                ForEach(Meal.all) { m in
                    HStack(spacing: 8) {
                        Image(systemName: m.symbol).frame(width: 18)
                        Text(m.name).font(.system(size: 13, weight: m.id == e.meal.id ? .heavy : .regular, design: .rounded))
                        Spacer()
                        Text(m.timeText).font(.system(size: 13, design: .rounded).monospacedDigit())
                    }
                    .opacity(m.id == e.meal.id ? 1 : 0.6)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
        }
    }
}

struct ComidasWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "ComidasWidget", provider: Provider()) { entry in
            ComidasView(e: entry)
                .containerBackground(entry.meal.gradient, for: .widget)
        }
        .configurationDisplayName("Comidas")
        .description("Tu próxima comida del día.")
        #if os(iOS)
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline])
        #else
        .supportedFamilies([.systemSmall, .systemMedium])
        #endif
    }
}

@main
struct ComidasBundle: WidgetBundle {
    var body: some Widget { ComidasWidget() }
}
