import Foundation

var calendar = Calendar(identifier: .gregorian)
calendar.timeZone = TimeZone(identifier: "UTC")!
let us = Locale(identifier: "en_US")
let midnight = calendar.date(from: DateComponents(year: 2026, month: 12, day: 22))!
func at(_ h: Int) -> Date { midnight.addingTimeInterval(Double(h) * 3600) }
func day(_ feels: (Int) -> Double, rain: (Int) -> Double = { _ in 0 }) -> [HourWeather] {
    (0..<48).map { HourWeather(date: at($0), feels: feels($0 % 24), rainChance: rain($0 % 24), rain: 0, uv: 1) }
}
func expect(_ ok: Bool, _ what: String) {
    if !ok { print("FAIL: \(what)"); exit(1) }
    print("ok: \(what)")
}
func plan(_ hours: [HourWeather], _ hour: Int, _ offset: Double = 0) -> Plan {
    makePlan(hours: hours, now: at(hour), offset: offset, calendar: calendar, locale: us)
}
func when(_ p: Plan, _ g: Garment) -> String? {
    p.items.first { $0.garment == g }?.when.replacingOccurrences(of: "\u{202f}", with: " ")
}

let mild = day { _ in 25 }
expect(plan(mild, 9).items.map(\.garment) == [.tee, .shorts], "warm day is tee and shorts")
expect(when(plan(mild, 9), .tee) == "All day", "constant item is all day")

let swing = day { $0 < 12 ? 6 : $0 < 17 ? 18 : 3 }
expect(when(plan(swing, 8), .coat) == "Now to 12 PM\n& from 5 PM", "coat morning and evening")
expect(when(plan(swing, 8), .shirt) == "12 PM to 5 PM", "long sleeves midday")
expect(when(plan(swing, 13), .coat) == "From 5 PM", "coat later")
expect(plan(swing, 8).top(2).allSatisfy(\.wornNow), "limited slots keep what is worn now")

expect(plan(day({ _ in 15 }), 9, -Store.step).items.contains { $0.garment == .sweater }, "too cold dresses warmer")
expect(plan(day({ _ in 15 }), 9, Store.step).items.map(\.garment) == [.shirt, .trousers], "too warm drops the jacket")

let wet = plan(day({ _ in 12 }, rain: { $0 >= 14 ? 80 : 0 }), 9)
expect(when(wet, .umbrella) == "From 2 PM" && when(wet, .jacket) == "Now to 2 PM" && when(wet, .raincoat) == "From 2 PM", "raincoat replaces jacket when rain starts")

let late = plan(swing, 23)
expect(late.isTomorrow && !late.items.isEmpty && !late.items.contains { $0.wornNow }, "late night shows tomorrow")
expect(plan([], 9).items.isEmpty, "no data gives no items")
