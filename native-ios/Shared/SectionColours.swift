/// Presentation only: section colours never alter persisted themes or records.
enum LogbookSection: String, CaseIterable {
    case training, food, progress, sleep, hydration, weight, supplements

    func seed(light: Bool) -> String {
        switch self {
        case .training: light ? "#2869A7" : "#A6CEFF"
        case .food: light ? "#167860" : "#8DE6CA"
        case .progress: light ? "#926A23" : "#E8CA87"
        case .sleep: light ? "#7154A0" : "#CCB8EF"
        case .hydration: light ? "#2465A5" : "#72C8EE"
        case .weight: light ? "#167476" : "#8BE0DC"
        case .supplements: light ? "#8A5F13" : "#E8C77F"
        }
    }
}

extension ThemePalette {
    func tinted(for section: LogbookSection) -> ThemePalette {
        if sectionIdentity == section { return self }
        let sectionAccent = PaletteContrast.composite(accent, over: section.seed(light: light), opacity: 0.12)
        let hue = PaletteContrast.composite(accent, over: section.seed(light: true), opacity: 0.12)
        let surfaceSeed = light ? PaletteContrast.composite(hue, over: "#FFFFFF", opacity: 0.18) : hue
        let base = PaletteContrast.composite(surface, over: light ? "#FFFFFF" : "#000000", opacity: 0.88)
        let originalText = [readable(text), readable(muted)]
        var tint = base
        // Explicit labels inside existing cards retain their theme foregrounds.
        // Keep those readable too, rather than relying on parent inheritance.
        for amount in [light ? 0.70 : 0.38, 0.30, 0.22, 0.14, 0.08, 0.0] {
            let candidate = PaletteContrast.composite(surfaceSeed, over: base, opacity: amount)
            let surfaces = [PaletteContrast.composite(candidate, over: "#000000", opacity: cardOpacity),
                            PaletteContrast.composite(candidate, over: "#FFFFFF", opacity: cardOpacity)]
            if originalText.allSatisfy({ foreground in surfaces.allSatisfy { PaletteContrast.ratio(foreground, $0) >= 4.5 } }) {
                tint = candidate; break
            }
        }
        var result = ThemePalette(surface: tint, text: text, muted: muted, accent: sectionAccent, onAccent: onAccent, light: light)
        result.sectionIdentity = section
        return result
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
