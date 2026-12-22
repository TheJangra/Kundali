import SwiftUI
import WidgetKit

struct Entry: TimelineEntry {
    var date: Date
    var state: WardrobeState?
    var message: String = ""
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry { sample() }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        if context.isPreview { return completion(sample()) }
        Task { completion(await entries().first!) }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        Task {
            let list = await entries()
            let retry = list.first?.state == nil ? 15.0 : 60.0
            completion(Timeline(entries: list, policy: .after(Date().addingTimeInterval(retry * 60))))
        }
    }

    /// One entry now and one per upcoming hour, in case iOS delays the next reload.
    private func entries() async -> [Entry] {
        let now = Date()
        do {
            let forecast = try await Weather.current(now: now)
            let calendar = Calendar.current
            let thisHour = calendar.dateInterval(of: .hour, for: now)!.start
            let dates = [now] + (1...5).map { thisHour.addingTimeInterval(Double($0) * 3600) }
            let offset = Store.offset
            let list: [Entry] = dates.compactMap { date in
                let plan = makePlan(hours: forecast.hours, now: date, offset: offset)
                guard !plan.items.isEmpty,
                      let hour = forecast.hours.last(where: { $0.date <= date }) else { return nil }
                // Late at night the headline should match the day being planned.
                let shown = plan.isTomorrow
                    ? forecast.hours.first { $0.date > date && calendar.component(.hour, from: $0.date) == 7 } ?? hour
                    : hour
                return Entry(date: date, state: WardrobeState(plan: plan, feels: shown.feels, place: forecast.place, offset: offset))
            }
            return list.isEmpty ? [Entry(date: now, message: "Waiting for fresh weather")] : list
        } catch is LocationDenied {
            return [Entry(date: now, message: "Open Wardrobe to share your location")]
        } catch {
            return [Entry(date: now, message: "Can't reach the weather yet")]
        }
    }

    private func sample() -> Entry {
        let start = Calendar.current.startOfDay(for: Date())
        let hours = (0..<48).map { HourWeather(date: start.addingTimeInterval(Double($0) * 3600), feels: 11, rainChance: 10, rain: 0, uv: 2) }
        let plan = makePlan(hours: hours, now: start.addingTimeInterval(9 * 3600), offset: 0)
        return Entry(date: Date(), state: WardrobeState(plan: plan, feels: 11, place: nil, offset: 0))
    }
}

struct EntryView: View {
    @Environment(\.widgetFamily) private var family
    var entry: Entry

    var body: some View {
        Group {
            if let state = entry.state {
                WardrobeView(state: state, size: family == .systemSmall ? .small : family == .systemMedium ? .medium : .large)
            } else {
                MessageView(text: entry.message)
            }
        }
        .containerBackground(for: .widget) { WardrobeBackground() }
    }
}

@main
struct WardrobeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "Wardrobe", provider: Provider()) { EntryView(entry: $0) }
            .configurationDisplayName("Wardrobe")
            .description("What to wear where you are.")
            .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
            .contentMarginsDisabled()
    }
}
