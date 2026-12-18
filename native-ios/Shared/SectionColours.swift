import Foundation

/// Presentation only: section colours never alter persisted themes or records.
enum LogbookSection: String, CaseIterable {
    case training, food, progress, sleep, hydration, weight, supplements

    func seed(light: Bool) -> String {
        switch self {
        case .training: light ? "#245EC1" : "#A7CBFF"
        case .food: light ? "#117B4D" : "#8DE6B8"
        case .progress: light ? "#A96E12" : "#E8CA87"
        case .sleep: light ? "#7A36B0" : "#D2B3F4"
        case .hydration: light ? "#087D99" : "#72D8ED"
        case .weight: light ? "#167476" : "#8BE0DC"
        case .supplements: light ? "#9B590C" : "#EDC17A"
        }
    }
}

/// Only immutable colour values are cached. NSCache is thread-safe and bounded;
/// app, widget and Watch rendering never share mutable records through this cache.
final class PaletteRenderCache: @unchecked Sendable {
    static let shared = PaletteRenderCache()
    private final class Surfaces: NSObject { let value: [String]; init(_ value: [String]) { self.value = value } }
    private final class Palette: NSObject { let value: ThemePalette; init(_ value: ThemePalette) { self.value = value } }
    private let colours = NSCache<NSString, NSString>()
    private let surfaces = NSCache<NSString, Surfaces>()
    private let palettes = NSCache<NSString, Palette>()
    private init() { colours.countLimit = 4096; surfaces.countLimit = 256; palettes.countLimit = 256 }
    func colour(_ key: String, calculate: () -> String) -> String {
        if let value = colours.object(forKey: key as NSString) { return value as String }
        let value = calculate(); colours.setObject(value as NSString, forKey: key as NSString); return value
    }
    func surfaces(_ key: String, calculate: () -> [String]) -> [String] {
        if let value = surfaces.object(forKey: key as NSString) { return value.value }
        let value = calculate(); surfaces.setObject(Surfaces(value), forKey: key as NSString); return value
    }
    func palette(_ key: String, calculate: () -> ThemePalette) -> ThemePalette {
        if let value = palettes.object(forKey: key as NSString) { return value.value }
        let value = calculate(); palettes.setObject(Palette(value), forKey: key as NSString); return value
    }
}

extension ThemePalette {
    var renderKey: String { [surface, text, muted, accent, onAccent, light ? "light" : "dark", sectionIdentity?.rawValue ?? "theme"].joined(separator: "|") }
    func sectionSurface(for section: LogbookSection) -> String {
        let hue = PaletteContrast.composite(accent, over: section.seed(light: true), opacity: 0.08)
        let pigment = light ? PaletteContrast.composite(hue, over: "#FFFFFF", opacity: 0.38)
                            : PaletteContrast.composite("#000000", over: hue, opacity: 0.48)
        return PaletteContrast.composite(pigment, over: surface, opacity: 0.92)
    }
    func tinted(for section: LogbookSection) -> ThemePalette {
        if sectionIdentity == section { return self }
        return PaletteRenderCache.shared.palette(renderKey + "|" + section.rawValue) {
            let sectionAccent = PaletteContrast.composite(accent, over: section.seed(light: light), opacity: 0.08)
            var result = ThemePalette(surface: sectionSurface(for: section), text: text, muted: muted, accent: sectionAccent, onAccent: onAccent, light: light)
            result.sectionIdentity = section
            return result
        }
    }
    func prepareSectionColours() {
        for section in LogbookSection.allCases {
            let palette = tinted(for: section)
            _ = palette.textColor; _ = palette.mutedColor; _ = palette.accentColor
            _ = palette.trackColor; _ = palette.onAccentColor
        }
    }
}

extension HomeWidget {
    var visualSection: LogbookSection {
        if kind == .calendarHeatmap { return variant == "Workout Calendar" ? .training : .progress }
        if kind == .trainingStreak && variant == "Habits Streak" { return .progress }
        if kind == .mealTiming && variant == "Nutrition Adherence" { return .progress }
        switch kind {
        case .lastNight, .sleepChart, .sleepConsistency, .bedtimeTarget, .vitals: return .sleep
        case .weight, .weightTrend, .measurements: return .weight
        case .supplements: return .supplements
        case .water: return .hydration
        case .personalRecords: return .progress
        default:
            switch kind.family {
            case "Training": return .training
            case "Food": return .food
            default: return .progress
            }
        }
    }
}

extension HomePage {
    /// Infer from content, so renaming/reordering a page never changes its tint.
    /// Daily and other mixed pages retain each widget's own section colour.
    var visualSection: LogbookSection? {
        let sections = Set(widgets.map(\.visualSection))
        if sections.count == 1 { return sections.first }
        if !sections.isEmpty && sections.isSubset(of: [.food, .hydration]) { return .food }
        return nil
    }
}
