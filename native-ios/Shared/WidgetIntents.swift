import AppIntents
import WidgetKit

struct AddWidgetWaterIntent: AppIntent {
    static var title: LocalizedStringResource = "Add water"
    static var description = IntentDescription("Record 250 mL of water in Logbook without opening the app.")
    static var openAppWhenRun = false

    func perform() async throws -> some IntentResult {
        try WidgetWaterInbox.shared().enqueue(milliliters: 250)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
