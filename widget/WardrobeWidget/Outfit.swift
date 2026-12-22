import Foundation

/// Pure outfit rules: no UI, no networking. Temperatures are "feels like" in °C.
struct HourWeather: Codable, Equatable {
    var date: Date
    var feels: Double
    var rainChance: Double  // %
    var rain: Double        // mm
    var uv: Double
}

/// Declaration order is the order on the rail.
enum Garment: String, CaseIterable, Codable {
    case raincoat, coat, jacket, sweater, shirt, tee, trousers, shorts, scarf, beanie, gloves, sunhat, umbrella

    var title: String {
        switch self {
        case .raincoat: return "Raincoat"
        case .coat: return "Warm coat"
        case .jacket: return "Jacket"
        case .sweater: return "Sweater"
        case .shirt: return "Long sleeves"
        case .tee: return "T-shirt"
        case .trousers: return "Trousers"
        case .shorts: return "Shorts"
        case .scarf: return "Scarf"
        case .beanie: return "Beanie"
        case .gloves: return "Mittens"
        case .sunhat: return "Sun hat"
        case .umbrella: return "Umbrella"
        }
    }
}

func outfit(for hour: HourWeather, offset: Double) -> Set<Garment> {
    let t = hour.feels + offset
    let wet = hour.rainChance >= 50 || hour.rain >= 0.2
    var worn: Set<Garment> = []
    worn.insert(t >= 20 ? .tee : t >= 14 ? .shirt : .sweater)
    worn.insert(t >= 22 ? .shorts : .trousers)
    if t < 8 { worn.insert(.coat) }
    else if wet { worn.insert(.raincoat) }
    else if t < 16 { worn.insert(.jacket) }
    if wet { worn.insert(.umbrella) }
    if t < 6 { worn.insert(.scarf) }
    if t < 4 { worn.insert(.beanie) }
    if t < 2 { worn.insert(.gloves) }
    if hour.uv >= 5 && !wet { worn.insert(.sunhat) }
    return worn
}

struct PlanItem: Equatable {
    var garment: Garment
    var wornNow: Bool
    var when: String
}

struct Plan: Equatable {
    var items: [PlanItem]
    var isTomorrow: Bool

    /// The most useful `slots` items (worn now first), shown in rail order.
    func top(_ slots: Int) -> [PlanItem] {
        let ranked = items.filter(\.wornNow) + items.filter { !$0.wornNow }
        let keep = Set(ranked.prefix(slots).map(\.garment))
        return items.filter { keep.contains($0.garment) }
    }
}

/// Covers the rest of today (through 9 PM); from 10 PM it shows tomorrow from 7 AM.
func makePlan(hours: [HourWeather], now: Date, offset: Double,
              calendar: Calendar = .current, locale: Locale = .current) -> Plan {
    let isTomorrow = calendar.component(.hour, from: now) >= 22
    let day = isTomorrow ? calendar.date(byAdding: .day, value: 1, to: now)! : now
    let first = isTomorrow ? 7 : calendar.component(.hour, from: now)
    let window = hours
        .filter { calendar.isDate($0.date, inSameDayAs: day) }
        .filter { (first...21).contains(calendar.component(.hour, from: $0.date)) }
        .sorted { $0.date < $1.date }
    let worn = window.map { outfit(for: $0, offset: offset) }

    let formatter = DateFormatter()
    formatter.locale = locale
    formatter.calendar = calendar
    formatter.timeZone = calendar.timeZone
    formatter.setLocalizedDateFormatFromTemplate("j")
    func clock(_ index: Int) -> String {
        // An index one past the end means an hour after the last one.
        let date = index < window.count ? window[index].date : window[window.count - 1].date.addingTimeInterval(3600)
        return formatter.string(from: date)
    }

    let items: [PlanItem] = Garment.allCases.compactMap { garment in
        var runs: [Range<Int>] = []
        for i in worn.indices where worn[i].contains(garment) {
            // A one-hour gap isn't worth taking something off for.
            if let last = runs.last, i - last.upperBound <= 1 { runs[runs.count - 1] = last.lowerBound..<(i + 1) }
            else { runs.append(i..<(i + 1)) }
        }
        guard let first = runs.first else { return nil }
        func describe(_ run: Range<Int>) -> String {
            let fromStart = run.lowerBound == 0, toEnd = run.upperBound == window.count
            if fromStart && toEnd { return "All day" }
            if fromStart { return isTomorrow ? "Until \(clock(run.upperBound))" : "Now to \(clock(run.upperBound))" }
            if toEnd { return "From \(clock(run.lowerBound))" }
            return "\(clock(run.lowerBound)) to \(clock(run.upperBound))"
        }
        // A second stretch gets its own line, so it says when to put the item back on.
        var when = describe(first)
        if runs.count > 1 {
            let next = describe(runs[1])
            when += "\n& " + next.prefix(1).lowercased() + next.dropFirst()
        }
        return PlanItem(garment: garment, wornNow: first.lowerBound == 0 && !isTomorrow, when: when)
    }
    return Plan(items: items, isTomorrow: isTomorrow)
}
