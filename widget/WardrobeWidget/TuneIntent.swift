import AppIntents

struct TuneIntent: AppIntent {
    static var title: LocalizedStringResource = "Tune outfit"
    static var isDiscoverable = false

    @Parameter(title: "Too cold")
    var tooCold: Bool

    init() {}
    init(tooCold: Bool) { self.tooCold = tooCold }

    // WidgetKit reloads the timeline by itself once this returns.
    func perform() async throws -> some IntentResult {
        Store.offset += tooCold ? -Store.step : Store.step
        return .result()
    }
}
