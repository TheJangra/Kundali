import Foundation

struct Forecast: Codable {
    var hours: [HourWeather]
    var fetched: Date
    var latitude: Double
    var longitude: Double
    var place: String?
}

/// Lives in the widget extension's own defaults: the buttons run there too.
enum Store {
    static let step = 1.5
    static let limit = 7.5

    /// Added to "feels like". Negative means "I run cold", so dress warmer.
    static var offset: Double {
        get { UserDefaults.standard.double(forKey: "offset") }
        set { UserDefaults.standard.set(min(limit, max(-limit, newValue)), forKey: "offset") }
    }

    static var forecast: Forecast? {
        get { UserDefaults.standard.data(forKey: "forecast").flatMap { try? JSONDecoder().decode(Forecast.self, from: $0) } }
        set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: "forecast") }
    }
}
