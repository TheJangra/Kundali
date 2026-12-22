import CoreLocation
import SwiftUI
import WidgetKit

/// The app exists to ask for location; everything else happens in the widget.
final class Permission: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var status: CLAuthorizationStatus = .notDetermined

    override init() {
        super.init()
        manager.delegate = self
    }

    func ask() { manager.requestWhenInUseAuthorization() }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        status = manager.authorizationStatus
        WidgetCenter.shared.reloadAllTimelines()
    }
}

struct ContentView: View {
    @StateObject private var permission = Permission()

    var body: some View {
        VStack(spacing: 20) {
            Text("Wardrobe").font(.system(.largeTitle, design: .serif).bold())
            switch permission.status {
            case .notDetermined:
                Text("Your widget needs to know where you are to check the weather.")
                Button("Share my location") { permission.ask() }.buttonStyle(.borderedProminent)
            case .denied, .restricted:
                Text("Location is off. Turn it on for Wardrobe and its widgets.")
                Link("Open Settings", destination: URL(string: UIApplication.openSettingsURLString)!)
            default:
                Text("All set. Touch and hold your Home Screen, tap Edit, then Add Widget, and choose Wardrobe.")
            }
            Link("Weather data by Open-Meteo.com", destination: URL(string: "https://open-meteo.com/")!)
                .font(.footnote)
        }
        .multilineTextAlignment(.center)
        .padding(32)
    }
}

@main
struct WardrobeApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}
