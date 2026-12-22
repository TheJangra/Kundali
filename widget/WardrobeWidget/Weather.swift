import CoreLocation
import Foundation

/// Open-Meteo: free for non-commercial use, no key.
enum Weather {
    private struct Response: Decodable {
        struct Hourly: Decodable {
            var time: [Double]
            var apparent_temperature: [Double?]
            var precipitation_probability: [Double?]
            var precipitation: [Double?]
            var uv_index: [Double?]
        }
        var hourly: Hourly
    }

    static func current(now: Date = Date()) async throws -> Forecast {
        let cached = Store.forecast
        // A button tap reloads the widget; answer it at once from the cache.
        if let cached, now.timeIntervalSince(cached.fetched) < 15 * 60 { return cached }
        do {
            let location = try await Locator().locate()
            // Two decimals (about 1 km) is plenty for weather and shares less.
            let lat = (location.coordinate.latitude * 100).rounded() / 100
            let lon = (location.coordinate.longitude * 100).rounded() / 100
            var url = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
            url.queryItems = [
                URLQueryItem(name: "latitude", value: String(lat)),
                URLQueryItem(name: "longitude", value: String(lon)),
                URLQueryItem(name: "hourly", value: "apparent_temperature,precipitation_probability,precipitation,uv_index"),
                URLQueryItem(name: "forecast_days", value: "2"),
                URLQueryItem(name: "timezone", value: "auto"),
                URLQueryItem(name: "timeformat", value: "unixtime"),
            ]
            let (data, response) = try await URLSession.shared.data(from: url.url!)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
            let h = try JSONDecoder().decode(Response.self, from: data).hourly
            let hours: [HourWeather] = h.time.indices.compactMap { i in
                guard let feels = h.apparent_temperature[i] else { return nil }
                return HourWeather(date: Date(timeIntervalSince1970: h.time[i]), feels: feels,
                                   rainChance: h.precipitation_probability[i] ?? 0,
                                   rain: h.precipitation[i] ?? 0, uv: h.uv_index[i] ?? 0)
            }
            let place = try? await CLGeocoder().reverseGeocodeLocation(location).first?.locality
            let fresh = Forecast(hours: hours, fetched: now, latitude: lat, longitude: lon, place: place)
            Store.forecast = fresh
            return fresh
        } catch {
            // Offline or no fix: an older forecast still beats a blank widget.
            if let cached, now.timeIntervalSince(cached.fetched) < 12 * 3600, !(error is LocationDenied) { return cached }
            throw error
        }
    }
}

struct LocationDenied: Error {}

@MainActor
final class Locator: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocation, Error>?

    func locate() async throws -> CLLocation {
        guard manager.isAuthorizedForWidgetUpdates else { throw LocationDenied() }
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        if let recent = manager.location, recent.timestamp.timeIntervalSinceNow > -900 { return recent }
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            manager.requestLocation()
            // Widgets get little run time, so don't wait forever for a fix.
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(8))
                if let old = manager.location { finish(.success(old)) }
                else { finish(.failure(CLError(.locationUnknown))) }
            }
        }
    }

    private func finish(_ result: Result<CLLocation, Error>) {
        continuation?.resume(with: result)
        continuation = nil
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Task { @MainActor in if let last = locations.last { finish(.success(last)) } }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            if let old = self.manager.location { finish(.success(old)) } else { finish(.failure(error)) }
        }
    }
}
