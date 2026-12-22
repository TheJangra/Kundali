import AppIntents
import SwiftUI

enum Palette {
    static let teal = Color(red: 0.055, green: 0.306, blue: 0.322)
    static let tealLight = Color(red: 0.090, green: 0.400, blue: 0.408)
    static let cream = Color(red: 1.0, green: 0.953, blue: 0.863)
    static let ink = Color(red: 0.169, green: 0.114, blue: 0.180)
    static let brass = Color(red: 0.914, green: 0.769, blue: 0.416)
}

enum WidgetSize { case small, medium, large }

struct WardrobeState {
    var plan: Plan
    var feels: Double       // °C, untuned
    var place: String?
    var offset: Double
}

struct WardrobeBackground: View {
    var body: some View {
        RadialGradient(colors: [Palette.tealLight, Palette.teal], center: .top, startRadius: 0, endRadius: 320)
    }
}

struct GarmentImage: View {
    var garment: Garment
    var body: some View {
        picture.scaledToFit().accessibilityLabel(garment.title)
    }
    private var picture: some View {
        #if PREVIEW
        return Image(nsImage: PreviewArt.load(garment.rawValue)).resizable()
        #else
        if #available(iOS 18.0, *) {
            // Keep the colours when the Home Screen is tinted or clear.
            return AnyView(Image(garment.rawValue).resizable().widgetAccentedRenderingMode(.fullColor))
        }
        return AnyView(Image(garment.rawValue).resizable())
        #endif
    }
}

/// A brass rail with clothes hanging from it.
struct Rail: View {
    var items: [PlanItem]
    var showTimes: Bool
    var overlap: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let twoLines = items.contains { $0.when.contains("\n") }
            let labels: CGFloat = showTimes ? (twoLines ? 40 : 27) : 0
            let count = CGFloat(max(items.count, 1))
            let width = min(geo.size.width / (count - (count - 1) * overlap), (geo.size.height - labels) * 300 / 360)
            let height = width * 360 / 300
            let cell = showTimes ? geo.size.width / count : width * (1 - overlap)
            ZStack(alignment: .top) {
                // The hooks curl over the rail, 7% down each drawing.
                rail.offset(y: height * 0.07 - 3)
                HStack(alignment: .top, spacing: 0) {
                    ForEach(items, id: \.garment) { item in
                        VStack(spacing: 0) {
                            GarmentImage(garment: item.garment).frame(width: width, height: height)
                            if showTimes {
                                Text(item.garment.title).font(.system(size: 11, weight: .bold, design: .serif))
                                Text(item.when).font(.system(size: 11, design: .serif)).opacity(0.85)
                                    .lineLimit(2).multilineTextAlignment(.center)
                            }
                        }
                        .lineLimit(1).minimumScaleFactor(0.6)
                        .foregroundStyle(Palette.cream)
                        .frame(width: cell)
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: showTimes ? .top : .center)
        }
    }

    private var rail: some View {
        HStack(spacing: 0) {
            Circle().fill(Palette.brass).frame(width: 9, height: 9)
            Rectangle().fill(Palette.brass).frame(height: 4)
            Circle().fill(Palette.brass).frame(width: 9, height: 9)
        }
    }
}

struct TuneButton: View {
    var tooCold: Bool
    var body: some View {
        Button(intent: TuneIntent(tooCold: tooCold)) {
            Text(tooCold ? "Too cold" : "Too warm")
                .font(.system(size: 12, weight: .bold, design: .serif))
                .foregroundStyle(Palette.ink)
                .lineLimit(1).fixedSize()
                .padding(.horizontal, 11).padding(.vertical, 6)
                .background(Capsule().fill(tooCold ? Color(red: 0.66, green: 0.86, blue: 0.97) : Color(red: 1.0, green: 0.72, blue: 0.50)))
        }
        .buttonStyle(.plain)
    }
}

struct WardrobeView: View {
    var state: WardrobeState
    var size: WidgetSize

    private var temperature: String {
        Measurement(value: state.feels, unit: UnitTemperature.celsius)
            .formatted(.measurement(width: .narrow, usage: .weather, numberFormatStyle: .number.precision(.fractionLength(0))))
    }

    private var subtitle: String {
        var parts: [String] = []
        if state.plan.isTomorrow { parts.append("Tomorrow") }
        if let place = state.place { parts.append(place) }
        let taps = Int((abs(state.offset) / Store.step).rounded())
        if taps > 0 && size != .small { parts.append("tuned \(state.offset < 0 ? "warmer" : "cooler") \(taps)") }
        return parts.joined(separator: " · ")
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            Text(temperature).font(.system(size: size == .large ? 26 : 20, weight: .heavy, design: .serif))
            Text(subtitle).font(.system(size: 11, design: .serif)).opacity(0.85)
        }
        .foregroundStyle(Palette.cream)
        .lineLimit(1)
    }

    var body: some View {
        switch size {
        case .small:
            VStack(alignment: .leading, spacing: 4) {
                header
                Rail(items: state.plan.top(3), showTimes: false, overlap: 0.34)
                    .padding(.horizontal, -6)
            }
            .padding(12)
        case .medium:
            VStack(spacing: 4) {
                HStack(spacing: 6) {
                    header
                    Spacer(minLength: 0)
                    TuneButton(tooCold: true)
                    TuneButton(tooCold: false)
                }
                Rail(items: state.plan.top(4), showTimes: true)
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
        case .large:
            let items = state.plan.top(8)
            let firstRow = items.count > 3 ? (items.count + 1) / 2 : items.count
            VStack(spacing: 8) {
                HStack { header; Spacer(minLength: 0) }
                Rail(items: Array(items.prefix(firstRow)), showTimes: true)
                if items.count > firstRow {
                    Rail(items: Array(items.dropFirst(firstRow)), showTimes: true)
                }
                HStack(spacing: 10) {
                    TuneButton(tooCold: true)
                    TuneButton(tooCold: false)
                }
            }
            .padding(14)
        }
    }
}

struct MessageView: View {
    var text: String
    var body: some View {
        VStack(spacing: 6) {
            GarmentImage(garment: .coat)
            Text(text)
                .font(.system(size: 13, weight: .bold, design: .serif))
                .multilineTextAlignment(.center)
                .foregroundStyle(Palette.cream)
        }
        .padding(12)
    }
}
