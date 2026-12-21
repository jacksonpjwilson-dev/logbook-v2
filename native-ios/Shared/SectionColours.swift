import Foundation
import SwiftUI

/// Presentation only: section colours never alter persisted themes or records.
enum LogbookSection: String, CaseIterable {
    case training, food, progress, achievements, sleep, hydration, weight, supplements

    func seed(light: Bool) -> String {
        switch self {
        case .training: light ? "#245EC1" : "#A7CBFF"
        case .food: light ? "#117B4D" : "#8DE6B8"
        case .progress: light ? "#4E6689" : "#ACC0DC"
        case .achievements: light ? "#8A691F" : "#E8CF94"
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
    var renderKey: String { [surface, text, muted, accent, onAccent, light ? "light" : "dark", sectionIdentity?.rawValue ?? "theme", materialAccent ?? accent, String(semanticChroma), surfaceTreatment.rawValue, typography.rawValue, wallpaperText ?? "inherit", wallpaperFooterText ?? "inherit"].joined(separator: "|") }
    /// Category affects accents only. Materials and typography belong to the theme.
    private func semanticSeed(_ section: LogbookSection) -> String {
        let seed = section.seed(light: light)
        let neutral = light ? "#53606B" : "#BDCAD2"
        let desaturated = PaletteContrast.composite(seed, over: neutral, opacity: semanticChroma)
        let adapted = PaletteContrast.composite(materialAccent ?? accent, over: desaturated, opacity: 0.08)
        return adapted
    }
    func semanticHex(_ section: LogbookSection) -> String { readable(semanticSeed(section)) }
    func semanticColor(_ section: LogbookSection) -> Color { Color(hex: semanticHex(section)) }
    /// Graphics need non-text contrast; using text lightening can erase their hue.
    /// Existing themes retain their accepted colours exactly.
    func graphicHex(_ section: LogbookSection) -> String {
        guard surfaceTreatment.isCinematic else { return semanticHex(section) }
        return PaletteContrast.foreground(semanticSeed(section), on: protectedSurfaces, minimum: 3)
    }
    func graphicColor(_ section: LogbookSection) -> Color { Color(hex: graphicHex(section)) }
    var completionGraphicHex: String {
        guard surfaceTreatment.isCinematic else { return completionHex }
        return PaletteContrast.foreground(light ? "#237455" : "#8ADCB2", on: protectedSurfaces, minimum: 3)
    }
    var completionGraphicColor: Color { Color(hex: completionGraphicHex) }
    var completionColor: Color { Color(hex: completionHex) }
    var completionHex: String { readable(light ? "#237455" : "#8ADCB2") }
    func trackingIconHex(completed: Bool, future: Bool, workoutCompleted: Bool) -> String {
        if workoutCompleted {
            return completed ? "#A2F1C6" : future ? "#A3B0C2" : "#D9E1EA"
        }
        return completed ? completionGraphicHex : future ? PaletteContrast.composite(readable(muted), over: surface, opacity: 0.55) : readable(muted)
    }
    func accented(for section: LogbookSection) -> ThemePalette {
        if sectionIdentity == section { return self }
        return PaletteRenderCache.shared.palette(renderKey + "|" + section.rawValue) {
            var result = ThemePalette(surface: surface, text: text, muted: muted, accent: semanticHex(section), onAccent: onAccent, light: light)
            result.materialAccent = materialAccent ?? accent
            result.semanticChroma = semanticChroma
            result.surfaceTreatment = surfaceTreatment
            result.typography = typography
            result.wallpaperText = wallpaperText
            result.wallpaperFooterText = wallpaperFooterText
            result.sectionIdentity = section
            return result
        }
    }
    func prepareSectionColours() {
        for section in LogbookSection.allCases {
            let palette = accented(for: section)
            _ = palette.textColor; _ = palette.mutedColor; _ = palette.accentColor
            _ = palette.trackColor; _ = palette.onAccentColor
            _ = palette.graphicColor(section); _ = palette.completionGraphicColor
        }
    }
}

extension HomeWidget {
    var visualSection: LogbookSection {
        if kind == .calendarHeatmap { return variant == "Workout Calendar" ? .training : .progress }
        if kind == .trainingStreak { return .achievements }
        if kind == .mealTiming && variant == "Nutrition Adherence" { return .food }
        switch kind {
        case .lastNight, .sleepChart, .sleepConsistency, .bedtimeTarget, .vitals: return .sleep
        case .weight, .weightTrend, .measurements: return .weight
        case .supplements: return .supplements
        case .water: return .hydration
        case .personalRecords: return .achievements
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

/// Presentation fraction only; persisted intake, targets and remaining values are unchanged.
enum WidgetProgress {
    static func fraction(_ consumed: Double, goal: Double?) -> Double {
        guard consumed.isFinite, let goal, goal.isFinite, goal > 0 else { return 0 }
        return min(1, max(0, consumed / goal))
    }
}
