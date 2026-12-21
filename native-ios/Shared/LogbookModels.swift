import Foundation
import SwiftUI

enum LogbookTheme: String, CaseIterable, Codable, Identifiable, Equatable {
    case defaultTheme = "default"
    case modernClean = "modern-clean"
    case sunsetVibes = "sunset-vibes"
    case oceanBreeze = "ocean-breeze"
    case monochromePro = "monochrome-pro"
    case softPastel = "soft-pastel"
    case premiumGlass = "premium-glass"
    case mountainDawn = "mountain-dawn"
    case coastalMinimal = "coastal-minimal"
    case midnightLuxe = "midnight-luxe"
    case cherryBlossom = "cherry-blossom"
    case arcticMountain = "arctic-mountain"
    case slateGlass = "slate-glass"
    case midnightGlass = "midnight-glass"
    case monochrome = "monochrome"
    case neonGradient = "neon-gradient"
    case tealCoral = "teal-coral"
    case eventHorizon = "event-horizon"
    case imperial, aurora, holographic, glacier, cybernetic, apex
    case obsidianFlame = "obsidian-flame"

    case ironworks = "ironworks"
    case blueprint = "blueprint"
    case olympian = "olympian"
    case pulse = "pulse"
    case titan = "titan"
    case sandstorm = "sandstorm"
    case dune = "dune"
    case emberClay = "ember-clay"
    case oliveStone = "olive-stone"
    case cocoa = "cocoa"
    case glacialDrift = "glacial-drift"
    case indigoVeil = "indigo-veil"
    case copperCoast = "copper-coast"
    case basalt = "basalt"

    /// Retained for decoding historical backups; these four are no longer selectable.
    var isRetired: Bool { [.softPastel, .mountainDawn, .coastalMinimal, .tealCoral].contains(self) }
    var availableReplacement: Self { isRetired ? .defaultTheme : self }
    static var selectable: [Self] { allCases.filter { !$0.isRetired } }
    enum Collection: String, CaseIterable, Identifiable {
        case essentials = "Essentials", scenic = "Scenic & Cinematic", materials = "Materials & Textures", performance = "Performance"
        var id: String { rawValue }
    }
    var collection: Collection {
        switch self {
        case .sunsetVibes, .oceanBreeze, .cherryBlossom, .arcticMountain, .eventHorizon, .aurora, .apex: .scenic
        case .imperial, .holographic, .glacier, .cybernetic, .obsidianFlame: .materials
        case .ironworks, .blueprint, .olympian, .pulse, .titan, .sandstorm, .dune, .emberClay, .oliveStone, .cocoa, .glacialDrift, .indigoVeil, .copperCoast, .basalt: .performance
        default: .essentials
        }
    }
    var id: String { rawValue }
    var title: String {
        switch self {
        case .defaultTheme: "Default"
        case .modernClean: "Modern Clean"
        case .sunsetVibes: "Sunset Vibes"
        case .oceanBreeze: "Ocean Breeze"
        case .monochromePro: "Monochrome Pro"
        case .softPastel: "Soft Pastel"
        case .premiumGlass: "Premium Glass"
        case .mountainDawn: "Mountain Dawn"
        case .coastalMinimal: "Coastal Minimal"
        case .midnightLuxe: "Midnight Luxe"
        case .cherryBlossom: "Cherry Blossom"
        case .arcticMountain: "Arctic Mountain"
        case .slateGlass: "Slate Glass"
        case .midnightGlass: "Midnight Glass"
        case .monochrome: "Monochrome"
        case .neonGradient: "Neon Gradient"
        case .tealCoral: "Teal & Coral"
        case .eventHorizon: "Event Horizon"
        case .imperial: "Imperial"
        case .aurora: "Aurora"
        case .holographic: "Holographic"
        case .glacier: "Glacier"
        case .cybernetic: "Cybernetic"
        case .apex: "Apex"
        case .obsidianFlame: "Obsidian Flame"
        case .ironworks: "Ironworks"
        case .blueprint: "Blueprint"
        case .olympian: "Olympian"
        case .pulse: "Pulse"
        case .titan: "Titan"
        case .sandstorm: "Sandstorm"
        case .dune: "Dune"
        case .emberClay: "Ember Clay"
        case .oliveStone: "Olive Stone"
        case .cocoa: "Cocoa"
        case .glacialDrift: "Glacial Drift"
        case .indigoVeil: "Indigo Veil"
        case .copperCoast: "Copper Coast"
        case .basalt: "Basalt"

        }
    }

    var palette: ThemePalette {
        var palette: ThemePalette = switch self {
        // Provisional starter values from the v2 handoff manifest. They remain
        // explicitly subject to visual review; the reference is conceptual.
        case .defaultTheme: .init(surface: "#D6E4F5", text: "#25456E", muted: "#426487", accent: "#2869A7", onAccent: "#FFFFFF", light: true)
        case .modernClean: .init(surface: "#1C3B82", text: "#FFFFFF", muted: "#DCE8FF", accent: "#B4F0E4", onAccent: "#123C37", light: false)
        case .sunsetVibes: .init(surface: "#4F2038", text: "#FFF9FA", muted: "#F5D9E1", accent: "#FFD599", onAccent: "#533117", light: false)
        case .oceanBreeze: .init(surface: "#064455", text: "#F5FEFF", muted: "#C9EDF2", accent: "#8AF0D5", onAccent: "#073B33", light: false)
        case .monochromePro: .init(surface: "#202226", text: "#FFFFFF", muted: "#D6D9DF", accent: "#E3E7EC", onAccent: "#20252B", light: false)
        case .softPastel: .init(surface: "#FFF8FF", text: "#27324E", muted: "#50586D", accent: "#4656A6", onAccent: "#FFFFFF", light: true)
        case .premiumGlass: .init(surface: "#1B3043", text: "#F8FBFF", muted: "#D5E0EB", accent: "#93E7D6", onAccent: "#123A33", light: false)
        case .mountainDawn: .init(surface: "#163A54", text: "#F8FCFF", muted: "#CEE2ED", accent: "#A1EBD5", onAccent: "#12392E", light: false)
        case .coastalMinimal: .init(surface: "#F5FCFF", text: "#173B52", muted: "#436174", accent: "#176B76", onAccent: "#FFFFFF", light: true)
        case .midnightLuxe: .init(surface: "#191815", text: "#FFF7E3", muted: "#E1D3B7", accent: "#E7C47B", onAccent: "#38280B", light: false)
        case .cherryBlossom: .init(surface: "#FFF2F6", text: "#4E2639", muted: "#795064", accent: "#A62964", onAccent: "#FFFFFF", light: true)
        case .arcticMountain: .init(surface: "#F1F8FF", text: "#183B59", muted: "#47627C", accent: "#216B9D", onAccent: "#FFFFFF", light: true)
        case .slateGlass: .init(surface: "#253446", text: "#F7FAFF", muted: "#D7E0EB", accent: "#B0CADF", onAccent: "#1D3448", light: false)
        case .midnightGlass: .init(surface: "#0C192D", text: "#F6FAFF", muted: "#C6D7F0", accent: "#9BC7FF", onAccent: "#122E58", light: false)
        case .monochrome: .init(surface: "#FAFBFC", text: "#20262F", muted: "#515C6B", accent: "#3D4B5C", onAccent: "#FFFFFF", light: true)
        case .neonGradient: .init(surface: "#131235", text: "#FBF7FF", muted: "#DED4FF", accent: "#D7AAFF", onAccent: "#3A145A", light: false)
        case .tealCoral: .init(surface: "#073D45", text: "#F6FFFE", muted: "#CBE8E8", accent: "#FFB3A2", onAccent: "#542A24", light: false)
        case .eventHorizon: .init(surface: "#17120E", text: "#FFFDFC", muted: "#E4DAD2", accent: "#F5C17C", onAccent: "#33210F", light: false)
        case .imperial: .init(surface: "#171716", text: "#FFFDFA", muted: "#E1DCD0", accent: "#E0C48C", onAccent: "#322714", light: false)
        case .aurora: .init(surface: "#10252C", text: "#F5FFFE", muted: "#D4EAE8", accent: "#79E6C4", onAccent: "#10382F", light: false)
        case .holographic: .init(surface: "#494D59", text: "#FFFFFF", muted: "#E8EAF4", accent: "#C9C7FA", onAccent: "#30314D", light: false)
        case .glacier: .init(surface: "#285D78", text: "#F8FDFF", muted: "#DBEDF6", accent: "#A2E4FA", onAccent: "#163B50", light: false)
        case .cybernetic: .init(surface: "#20282B", text: "#F6FEFF", muted: "#D1E2E5", accent: "#84E9EC", onAccent: "#103437", light: false)
        case .apex: .init(surface: "#292C32", text: "#FFFEFC", muted: "#E0E0DE", accent: "#E1DFD8", onAccent: "#303238", light: false)
        case .obsidianFlame: .init(surface: "#211714", text: "#FFFCF9", muted: "#E7DAD4", accent: "#FFB08C", onAccent: "#412017", light: false)
        case .ironworks: .init(surface: "#202328", text: "#FAFBFC", muted: "#D4D8DC", accent: "#DA8A81", onAccent: "#FFFFFF", light: false)
        case .blueprint: .init(surface: "#102E44", text: "#F4FBFF", muted: "#CFDFEC", accent: "#9BD6F7", onAccent: "#FFFFFF", light: false)
        case .olympian: .init(surface: "#F4F1E8", text: "#292D30", muted: "#565A5B", accent: "#75613A", onAccent: "#FFFFFF", light: true)
        case .pulse: .init(surface: "#172326", text: "#F4FAF9", muted: "#CEDDD9", accent: "#91D6C5", onAccent: "#FFFFFF", light: false)
        case .titan: .init(surface: "#252C32", text: "#F6F9FC", muted: "#D8E1E8", accent: "#B0C8D9", onAccent: "#FFFFFF", light: false)
        case .sandstorm: .init(surface: "#F1E4D4", text: "#382D27", muted: "#67564B", accent: "#855438", onAccent: "#FFFFFF", light: true)
        case .dune: .init(surface: "#F3E6D2", text: "#382E24", muted: "#665848", accent: "#7A5A36", onAccent: "#FFFFFF", light: true)
        case .emberClay: .init(surface: "#F1DFD2", text: "#3F2D25", muted: "#6C5144", accent: "#995638", onAccent: "#FFFFFF", light: true)
        case .oliveStone: .init(surface: "#EAEBDD", text: "#30372B", muted: "#56604B", accent: "#56633D", onAccent: "#FFFFFF", light: true)
        case .cocoa: .init(surface: "#EADAC8", text: "#392B24", muted: "#655043", accent: "#78533E", onAccent: "#FFFFFF", light: true)
        case .glacialDrift: .init(surface: "#EDF2F1", text: "#273A46", muted: "#4D6470", accent: "#3F7084", onAccent: "#FFFFFF", light: true)
        case .indigoVeil: .init(surface: "#E6E4EC", text: "#333148", muted: "#5D596F", accent: "#615B89", onAccent: "#FFFFFF", light: true)
        case .copperCoast: .init(surface: "#EEE4D6", text: "#343B38", muted: "#58645F", accent: "#536F68", onAccent: "#FFFFFF", light: true)
        case .basalt: .init(surface: "#E1E0D8", text: "#30332F", muted: "#59605A", accent: "#5B6761", onAccent: "#FFFFFF", light: true)

        }
        switch self {
        case .monochrome, .monochromePro, .slateGlass, .midnightLuxe, .coastalMinimal, .imperial, .holographic, .apex: palette.semanticChroma = 0.34
        case .defaultTheme, .softPastel, .arcticMountain, .premiumGlass, .midnightGlass: palette.semanticChroma = 0.55
        default: palette.semanticChroma = 0.78
        }
        switch self {
        case .monochrome, .monochromePro, .coastalMinimal: palette.surfaceTreatment = .solid
        case .midnightLuxe, .slateGlass: palette.surfaceTreatment = .satin
        default: palette.surfaceTreatment = .frosted
        }
        switch self {
        case .eventHorizon, .obsidianFlame: palette.surfaceTreatment = .smokedGlass
        case .imperial: palette.surfaceTreatment = .metallicGlass
        case .aurora: palette.surfaceTreatment = .smokedGlass
        case .holographic: palette.surfaceTreatment = .silverGlass
        case .glacier: palette.surfaceTreatment = .crystalGlass
        case .cybernetic: palette.surfaceTreatment = .graphiteGlass
        case .apex: palette.surfaceTreatment = .slateGlass
        default: break
        }
        switch self {
        case .cybernetic, .neonGradient: palette.typography = .technical
        case .imperial, .midnightLuxe, .coastalMinimal: palette.typography = .editorial
        case .modernClean, .monochromePro, .premiumGlass, .slateGlass, .monochrome,
             .eventHorizon, .holographic, .glacier, .apex, .obsidianFlame: palette.typography = .modern
        default: palette.typography = .rounded
        }
        if collection == .performance {
            palette.surfaceTreatment = palette.light ? .sculptedGlass : .performanceGlass
            palette.semanticChroma = 0.42
            palette.typography = self == .blueprint ? .technical : self == .olympian ? .editorial : .modern
            // Header sits on artwork; card typography remains neutral and separately protected.
            if self == .cocoa { palette.wallpaperFooterText = "#FFFFFF" }
            palette.wallpaperText = [.emberClay, .cocoa, .indigoVeil, .copperCoast, .basalt].contains(self) ? "#FFFFFF" : palette.text
        }
        return palette
    }

    /// Shared semantic theme values used by the native Home surfaces. Existing
    /// themes keep their established rendering until their later review gate.
    var tokens: ThemeTokens {
        if self == .defaultTheme {
            return ThemeTokens(
                backgroundAsset: "default",
                backgroundBase: Color(hex: "#F3F7FC"),
                surfaceTint: palette.surfaceColor,
                text: palette.textColor,
                secondaryText: palette.mutedColor,
                accent: palette.accentColor,
                onAccent: palette.onAccentColor,
                cardOpacity: 0.86,
                cornerRadius: 22,
                borderOpacity: palette.widgetBorderOpacity,
                shadowOpacity: palette.widgetShadowOpacity,
                backgroundBlurRadius: 0,
                cardShadowRadius: palette.widgetShadowRadius,
                isLight: true
            )
        }
        return ThemeTokens(
            backgroundAsset: rawValue,
            backgroundBase: palette.surfaceColor,
            surfaceTint: palette.surfaceColor,
            text: palette.textColor,
            secondaryText: palette.mutedColor,
            accent: palette.accentColor,
            onAccent: palette.onAccentColor,
            cardOpacity: palette.cardOpacity,
            cornerRadius: 25,
            borderOpacity: palette.widgetBorderOpacity,
            shadowOpacity: palette.widgetShadowOpacity,
            backgroundBlurRadius: 0,
            cardShadowRadius: palette.widgetShadowRadius,
            isLight: palette.light
        )
    }
}

struct ThemeTokens {
    let backgroundAsset: String
    let backgroundBase: Color
    let surfaceTint: Color
    let text: Color
    let secondaryText: Color
    let accent: Color
    let onAccent: Color
    let cardOpacity: Double
    let cornerRadius: CGFloat
    let borderOpacity: Double
    let shadowOpacity: Double
    let backgroundBlurRadius: CGFloat
    let cardShadowRadius: CGFloat
    let isLight: Bool
}

struct ThemePalette {
    let surface: String
    let text: String
    let muted: String
    let accent: String
    let onAccent: String
    let light: Bool
    var sectionIdentity: LogbookSection? = nil
    var materialAccent: String? = nil
    var semanticChroma: Double = 0.55
    var surfaceTreatment: WidgetSurfaceTreatment = .frosted
    var typography: ThemeTypography = .rounded
    var wallpaperText: String? = nil
    var wallpaperFooterText: String? = nil
    var footerTextColor: Color { Color(hex: wallpaperFooterText ?? readable(text)) }
    var footerMutedColor: Color { Color(hex: wallpaperFooterText ?? readable(muted)) }
    var needsWallpaperControlProtection: Bool { light && usesLightWallpaperHeader }
    var headerTextColor: Color { Color(hex: wallpaperText ?? readable(text)) }
    var headerMutedColor: Color { Color(hex: wallpaperText ?? readable(muted)) }
    var usesLightWallpaperHeader: Bool { wallpaperText == "#FFFFFF" }

    var cardOpacity: Double {
        switch surfaceTreatment {
        case .sculptedGlass: 0.86
        case .performanceGlass: 0.82
        case .solid: 1
        case .satin: light ? 0.90 : 0.86
        case .frosted: light ? 0.86 : 0.78
        case .smokedGlass: 0.76
        case .metallicGlass: 0.76
        case .crystalGlass: 0.76
        case .silverGlass: 0.76
        case .graphiteGlass: 0.76
        case .slateGlass: 0.76
        }
    }
    var widgetShadowOpacity: Double { surfaceTreatment.isCinematic ? 0.30 : surfaceTreatment == .solid ? (light ? 0.05 : 0.10) : surfaceTreatment == .satin ? 0.15 : light ? 0.08 : 0.22 }
    var widgetShadowRadius: CGFloat { surfaceTreatment.isCinematic ? 14 : surfaceTreatment == .solid ? 4 : surfaceTreatment == .satin ? 8 : 12 }
    var widgetBorderOpacity: Double { surfaceTreatment.isCinematic ? 0.36 : surfaceTreatment == .solid ? 0.12 : surfaceTreatment == .satin ? 0.30 : light ? 0.24 : 0.36 }
    /// A darker, thinner tint exposes wallpaper without sacrificing white-text contrast.
    var materialSurface: String {
        surfaceTreatment.isCinematic && surfaceTreatment != .sculptedGlass ? PaletteContrast.composite("#000000", over: surface, opacity: 0.30) : surface
    }
    var surfaceColor: Color { Color(hex: materialSurface) }
    var borderColor: Color { Color(hex: readable(materialAccent ?? accent)) }
    var textColor: Color { Color(hex: readable(text)) }
    var mutedColor: Color { Color(hex: readable(muted)) }
    var accentColor: Color { Color(hex: readable(accent)) }
    var onAccentColor: Color { Color(hex: PaletteContrast.foreground(onAccent, on: [readable(accent)])) }
    var trackHex: String {
        PaletteRenderCache.shared.colour("track|" + renderKey) {
            let resting = PaletteContrast.composite(light ? "#71808C" : "#8B939D", over: surface, opacity: 0.18)
            return PaletteContrast.foreground(resting, on: protectedSurfaces, minimum: 3)
        }
    }
    var trackColor: Color { Color(hex: trackHex) }
    /// Decorative empty progress is subdued; readable chart lines and actual progress
    /// retain the existing contrast-protected colours.
    var progressTrackColor: Color { trackColor.opacity(light ? 0.18 : 0.22) }
    var protectedSurfaces: [String] {
        PaletteRenderCache.shared.surfaces(renderKey) {
            let base = [PaletteContrast.composite(materialSurface, over: "#000000", opacity: cardOpacity),
                        PaletteContrast.composite(materialSurface, over: "#FFFFFF", opacity: cardOpacity)]
            guard surfaceTreatment.isCinematic else { return base }
            // Include the actual glass reflection when protecting text contrast.
            return base + base.map { PaletteContrast.composite("#FFFFFF", over: $0, opacity: surfaceTreatment.reflectionOpacity) }
        }
    }
    func readable(_ hex: String) -> String { PaletteContrast.foreground(hex, on: protectedSurfaces) }
}

/// sRGB contrast is checked against both extreme wallpaper composites beneath cards at their approved opacity.
/// It preserves an existing color when it meets the threshold, otherwise deepens/lightens it.
enum PaletteContrast {
    static func channels(_ hex: String) -> [Double] {
        let clean = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        let number = UInt64(String(clean.prefix(6)), radix: 16) ?? 0
        return [Double((number >> 16) & 255), Double((number >> 8) & 255), Double(number & 255)].map { $0 / 255 }
    }
    static func hex(_ values: [Double]) -> String {
        "#" + values.map { String(format: "%02X", Int((min(1, max(0, $0)) * 255).rounded())) }.joined()
    }
    static func composite(_ front: String, over back: String, opacity: Double) -> String {
        hex(zip(channels(front), channels(back)).map { $0 * opacity + $1 * (1 - opacity) })
    }
    static func ratio(_ a: String, _ b: String) -> Double {
        func luminance(_ value: String) -> Double {
            let c = channels(value).map { $0 <= 0.04045 ? $0 / 12.92 : pow(($0 + 0.055) / 1.055, 2.4) }
            return c[0] * 0.2126 + c[1] * 0.7152 + c[2] * 0.0722
        }
        let x = luminance(a), y = luminance(b)
        return (max(x, y) + 0.05) / (min(x, y) + 0.05)
    }
    static func foreground(_ preferred: String, on surfaces: [String], minimum: Double = 4.5) -> String {
        let key = preferred + "|" + String(minimum) + "|" + surfaces.joined(separator: "|")
        return PaletteRenderCache.shared.colour(key) { calculateForeground(preferred, on: surfaces, minimum: minimum) }
    }
    private static func calculateForeground(_ preferred: String, on surfaces: [String], minimum: Double) -> String {
        func worst(_ color: String) -> Double { surfaces.map { ratio(color, $0) }.min() ?? 1 }
        if worst(preferred) >= minimum { return preferred }
        let destination = worst("#0A1728") > worst("#FFFFFF") ? "#0A1728" : "#FFFFFF"
        for step in 1...100 {
            let value = composite(destination, over: preferred, opacity: Double(step) / 100)
            if worst(value) >= minimum { return value }
        }
        return destination
    }
}

extension Color {
    init(hex: String) {
        let value = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        let number = UInt64(value, radix: 16) ?? 0
        let r, g, b, a: UInt64
        if value.count == 8 {
            (r, g, b, a) = (number >> 24, (number >> 16) & 0xFF, (number >> 8) & 0xFF, number & 0xFF)
        } else {
            (r, g, b, a) = (number >> 16, (number >> 8) & 0xFF, number & 0xFF, 255)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}

enum WidgetSize: String, Codable, CaseIterable, Identifiable, Equatable {
    case small, medium, large
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var rows: Int { self == .large ? 2 : 1 }
}

enum WidgetKind: String, Codable, CaseIterable, Identifiable, Equatable {
    case calories = "kcal", macros, protein, water, meals, quickLog = "favs", mealTiming = "timing", fibre, weeklyCalories = "kcalavg", easyNext = "easynext"
    case workoutSplit = "split", nextWorkout = "next", thisWeek = "week", lastWorkout = "last", personalRecords = "prs", volumeTrend = "volume", trainingStreak = "streak", muscleGroups = "muscles", restTimer = "rest", upcomingPlan = "plan"
    case lastNight = "sleeplast", sleepChart = "sleep7", sleepConsistency = "consist", weight, weightTrend = "wtrend", measurements = "measure", supplements = "supps", vitals, bedtimeTarget = "bedtime"
    case weeklySummary = "weeklysummary"
    case graph, calendarHeatmap = "calheat", monthSummary = "month", bestWeek = "bestweek", compare, milestones, journal, allTimeTotals = "totals", today

    var id: String { rawValue }
    var title: String {
        switch self {
        case .calories: "Calories left"
        case .macros: "Macros"
        case .protein: "Protein goal"
        case .water: "Water"
        case .meals: "Today’s meals"
        case .quickLog: "Quick log"
        case .mealTiming: "Meal timing"
        case .fibre: "Fibre"
        case .weeklyCalories: "Weekly calories"
        case .easyNext: "Easy Next"
        case .workoutSplit: "Workout split"
        case .nextWorkout: "Next workout"
        case .thisWeek: "This week"
        case .lastWorkout: "Last workout"
        case .personalRecords: "Personal records"
        case .volumeTrend: "Volume trend"
        case .trainingStreak: "Training streak"
        case .muscleGroups: "Muscle groups"
        case .restTimer: "Rest timer"
        case .upcomingPlan: "Upcoming plan"
        case .lastNight: "Last night"
        case .sleepChart: "Sleep chart"
        case .sleepConsistency: "Sleep consistency"
        case .weight: "Weight"
        case .weightTrend: "Weight trend"
        case .measurements: "Measurements"
        case .supplements: "Supplements"
        case .vitals: "Steps & resting HR"
        case .bedtimeTarget: "Bedtime target"
        case .weeklySummary: "Weekly Summary"
        case .graph: "Progress graph"
        case .calendarHeatmap: "Calendar heatmap"
        case .monthSummary: "Month summary"
        case .bestWeek: "Best week"
        case .compare: "Compare"
        case .milestones: "Milestones"
        case .journal: "Journal"
        case .allTimeTotals: "All-time totals"
        case .today: "Today"
        }
    }
    var family: String {
        switch self {
        case .calories, .macros, .protein, .water, .meals, .quickLog, .mealTiming, .fibre, .weeklyCalories, .easyNext: "Food"
        case .workoutSplit, .nextWorkout, .thisWeek, .lastWorkout, .personalRecords, .volumeTrend, .trainingStreak, .muscleGroups, .restTimer, .upcomingPlan: "Training"
        case .lastNight, .sleepChart, .sleepConsistency, .weight, .weightTrend, .measurements, .supplements, .vitals, .bedtimeTarget: "Body"
        case .weeklySummary, .graph, .calendarHeatmap, .monthSummary, .bestWeek, .compare, .milestones, .journal, .allTimeTotals: "History"
        case .today: "Home"
        }
    }
    var icon: String {
        switch self {
        case .calories, .weeklyCalories: "flame.fill"
        case .macros, .protein, .meals, .quickLog, .mealTiming, .fibre, .easyNext: "fork.knife"
        case .water: "drop.fill"
        case .workoutSplit, .nextWorkout, .lastWorkout, .upcomingPlan: "dumbbell.fill"
        case .weeklySummary, .thisWeek, .calendarHeatmap, .monthSummary: "calendar"
        case .personalRecords, .bestWeek, .milestones: "trophy.fill"
        case .volumeTrend, .graph, .compare, .allTimeTotals: "chart.xyaxis.line"
        case .trainingStreak, .sleepConsistency, .vitals: "checkmark.circle.fill"
        case .muscleGroups: "figure.strengthtraining.traditional"
        case .restTimer: "timer"
        case .lastNight, .sleepChart, .bedtimeTarget: "moon.fill"
        case .weight, .weightTrend: "scalemass.fill"
        case .measurements: "ruler"
        case .supplements: "pills.fill"
        case .journal: "book.closed.fill"
        case .today: "sun.max.fill"
        }
    }
}

struct HomeWidget: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var kind: WidgetKind
    var size: WidgetSize
    var row: Int
    var column: Int
    var variant: String?
    var nutritionVisualization: NutritionVisualization? = nil
}

struct HomePage: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String
    var widgets: [HomeWidget]
}

struct HomeState: Codable {
    var theme: LogbookTheme = .defaultTheme
    var pages: [HomePage] = HomeState.defaultPages
    var undoPages: [HomePage]? = nil
    var pageSelectorIntroduced: Bool? = nil
    var weeklySummaryIntroduced: Bool? = nil
    var hapticsEnabled = false
    var preferredWeightUnit = "kg"
    var dailyCalorieGoal: Double?
    var dailyProteinGoal: Double?

    static var defaultPages: [HomePage] {
        [
            defaultDailyPage,
            HomePage(name: "Training", widgets: [
                HomeWidget(kind: .workoutSplit, size: .large, row: 0, column: 0),
                HomeWidget(kind: .calendarHeatmap, size: .large, row: 2, column: 0, variant: "Workout Calendar")
            ]),
            HomePage(name: "Nutrition", widgets: [
                HomeWidget(kind: .calories, size: .large, row: 0, column: 0, variant: "Nutrition Today"),
                HomeWidget(kind: .meals, size: .medium, row: 2, column: 0),
                HomeWidget(kind: .fibre, size: .small, row: 3, column: 0, variant: "Nutrition Streak"),
                HomeWidget(kind: .easyNext, size: .small, row: 3, column: 1)
            ]),
            HomePage(name: "Progress", widgets: [
                HomeWidget(kind: .graph, size: .large, row: 0, column: 0),
                HomeWidget(kind: .weeklySummary, size: .medium, row: 2, column: 0),
                HomeWidget(kind: .personalRecords, size: .small, row: 3, column: 0),
                HomeWidget(kind: .mealTiming, size: .small, row: 3, column: 1, variant: "Nutrition Adherence")
            ])
        ]
    }

    static var defaultDailyPage: HomePage {
        HomePage(name: "Daily", widgets: [
            HomeWidget(kind: .calories, size: .large, row: 0, column: 0, variant: "Calories & Macros Remaining"),
            HomeWidget(kind: .nextWorkout, size: .medium, row: 2, column: 0),
            HomeWidget(kind: .trainingStreak, size: .small, row: 3, column: 0, variant: "Habits Streak"),
            HomeWidget(kind: .vitals, size: .small, row: 3, column: 1, variant: "Daily Check-in")
        ])
    }

    /// Keep the legacy kind decodable: the primary calendar uses the same kind.
    /// Remove only redundant activity variants; retain holes, IDs and undo safety.
    @discardableResult
    mutating func removeRetiredActivityHeatmaps() -> Bool {
        var changed = false
        for index in pages.indices {
            let count = pages[index].widgets.count
            pages[index].widgets.removeAll { $0.kind == .calendarHeatmap && $0.variant != "Workout Calendar" }
            changed = changed || count != pages[index].widgets.count
        }
        if var undo = undoPages {
            for index in undo.indices { undo[index].widgets.removeAll { $0.kind == .calendarHeatmap && $0.variant != "Workout Calendar" } }
            if undo != undoPages { undoPages = undo; changed = true }
        }
        return changed
    }

    /// Migrates only the untouched previous Daily default. User-arranged pages are preserved.
    @discardableResult
    mutating func migrateUntouchedDailyLayout() -> Bool {
        guard let index = pages.firstIndex(where: { $0.name == "Daily" }),
              Self.matchesPreviousDailyDefault(pages[index]) || Self.matchesPreviousNamedDailyDefault(pages[index]) else { return false }

        let previous = pages[index]
        var updated = Self.defaultDailyPage
        updated.id = previous.id
        for newIndex in updated.widgets.indices {
            if let old = previous.widgets.first(where: { $0.kind == updated.widgets[newIndex].kind }) {
                updated.widgets[newIndex].id = old.id
            }
        }
        pages[index] = updated
        return true
    }

    private static func matchesPreviousNamedDailyDefault(_ page: HomePage) -> Bool {
        guard page.widgets.count == 4 else { return false }
        let expected: [(WidgetKind, WidgetSize, Int, Int, String?)] = [
            (.calories, .large, 0, 0, "Calories & Protein Remaining"),
            (.nextWorkout, .medium, 2, 0, nil),
            (.trainingStreak, .small, 3, 0, "Habits Streak"),
            (.vitals, .small, 3, 1, "Daily Check-in")
        ]
        return expected.allSatisfy { item in
            page.widgets.contains {
                $0.kind == item.0 && $0.size == item.1 && $0.row == item.2 &&
                    $0.column == item.3 && $0.variant == item.4
            }
        }
    }

    private static func matchesPreviousDailyDefault(_ page: HomePage) -> Bool {
        guard page.widgets.count == 4 else { return false }
        let expected: [(WidgetKind, WidgetSize, Int, Int, String?)] = [
            (.calories, .medium, 0, 0, nil),
            (.nextWorkout, .medium, 1, 0, nil),
            (.trainingStreak, .small, 2, 0, "Habits Streak"),
            (.vitals, .small, 2, 1, "Daily Check-in")
        ]
        return expected.allSatisfy { expectedWidget in
            page.widgets.contains { widget in
                widget.kind == expectedWidget.0 && widget.size == expectedWidget.1 &&
                    widget.row == expectedWidget.2 && widget.column == expectedWidget.3 &&
                    widget.variant == expectedWidget.4
            }
        }
    }
}

enum ExerciseTrackingMode: String, Codable, CaseIterable, Identifiable {
    case weightAndReps = "weight-reps"
    case repsOnly = "reps"
    case duration = "duration"
    case weightAndDistance = "weight-distance"

    var id: String { rawValue }
    var title: String {
        switch self {
        case .weightAndReps: "Weight + reps"
        case .repsOnly: "Reps only"
        case .duration: "Duration"
        case .weightAndDistance: "Weight + distance"
        }
    }
}

struct ExerciseDefinition: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var group: String
    var secondary: [String] = []
    var equipment: String
    var description: String = ""
    var isCustom = false
    var trackingMode: ExerciseTrackingMode? = .weightAndReps
    /// Optional additions keep personal and historical catalogs decodable.
    var aliases: [String]? = nil
    var primaryMuscles: [String]? = nil
    var demonstrationAsset: String? = nil
    var demonstrationAssets: [String]? = nil
    var attribution: ExerciseAttribution? = nil
}

struct ExerciseAttribution: Codable, Hashable {
    var sourceURL: String
    var author: String
    var license: String
    var licenseURL: String
    var imageAuthor: String? = nil
    var imageLicense: String? = nil
    var imageLicenseURL: String? = nil
    var imageSourceURL: String? = nil
}

extension ExerciseDefinition {
    var primaryMuscleLabels: [String] { primaryMuscles ?? [group] }

    func matches(query: String, muscle: String? = nil, equipment filterEquipment: String? = nil) -> Bool {
        if let muscle, !primaryMuscleLabels.contains(where: { $0.localizedCaseInsensitiveCompare(muscle) == .orderedSame }) { return false }
        if let filterEquipment, !equipment.localizedCaseInsensitiveContains(filterEquipment) { return false }
        let words = query.split(whereSeparator: \.isWhitespace).map(String.init)
        let fields = [name, group, equipment, description] + (aliases ?? []) + primaryMuscleLabels + secondary
        return words.allSatisfy { word in fields.contains { $0.localizedCaseInsensitiveContains(word) } }
    }
}

struct PlannedSet: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var reps = 8
    var kind = "working"
}

struct PlannedExercise: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var exerciseID: String
    var name: String
    var muscle: String
    var equipment: String
    var sets: [PlannedSet] = (0..<3).map { _ in PlannedSet() }
    var supersetID: UUID?
    var restSeconds: Int? = nil
    var trackingMode: ExerciseTrackingMode? = nil
    var primaryMuscles: [String]? = nil
    var secondaryMuscles: [String]? = nil
}

struct WorkoutTemplate: Codable, Identifiable, Hashable {
    /// Optional so older saved plans decode without migration or data replacement.
    var targetMuscleIDs: [String]? = nil
    var id: UUID = UUID()
    var name: String
    var exercises: [PlannedExercise] = []
    var version = 1
}

struct WorkoutSet: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var weightKg: Double?
    var reps: Int = 8
    var completed = false
    var kind = "working"
    var durationSeconds: Int? = nil
    var distanceMeters: Double? = nil
}

struct WorkoutExercise: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var exerciseID: String
    var name: String
    var muscle: String
    var equipment: String
    var sets: [WorkoutSet]
    var supersetID: UUID?
    var notes = ""
    var restSeconds: Int? = nil
    var hasStarted: Bool? = false
    var trackingMode: ExerciseTrackingMode? = nil
    var primaryMuscles: [String]? = nil
    var secondaryMuscles: [String]? = nil
}

struct WorkoutRestTimer: Codable, Hashable {
    var baseDurationSeconds = 90
    var activeDurationSeconds: Int?
    var endsAt: Date?
    var currentDurationSeconds: Int { activeDurationSeconds ?? baseDurationSeconds }
    var pausedRemainingSeconds: Int?

    var isPaused: Bool { pausedRemainingSeconds != nil }

    func remainingSeconds(at date: Date = .now) -> Int {
        if let pausedRemainingSeconds { return max(0, pausedRemainingSeconds) }
        guard let endsAt else { return 0 }
        return max(0, Int(ceil(endsAt.timeIntervalSince(date))))
    }

    var isRunning: Bool { endsAt.map { pausedRemainingSeconds == nil && $0 > .now } ?? false }

    mutating func start(seconds: Int? = nil, at date: Date = .now) {
        let duration = min(600, max(0, seconds ?? baseDurationSeconds))
        activeDurationSeconds = duration
        endsAt = date.addingTimeInterval(TimeInterval(duration))
        pausedRemainingSeconds = nil
    }

    mutating func pause(at date: Date = .now) {
        guard let endsAt, pausedRemainingSeconds == nil else { return }
        pausedRemainingSeconds = max(0, Int(ceil(endsAt.timeIntervalSince(date))))
        self.endsAt = nil
    }

    mutating func resume(at date: Date = .now) {
        guard let pausedRemainingSeconds else { return }
        endsAt = date.addingTimeInterval(TimeInterval(max(0, pausedRemainingSeconds)))
        self.pausedRemainingSeconds = nil
    }

    mutating func addFifteenSeconds(at date: Date = .now) {
        activeDurationSeconds = min(600, currentDurationSeconds + 15)
        if let pausedRemainingSeconds {
            self.pausedRemainingSeconds = min(600, pausedRemainingSeconds + 15)
        } else {
            let remaining = remainingSeconds(at: date)
            endsAt = date.addingTimeInterval(TimeInterval(min(600, remaining + 15)))
        }
    }

    mutating func subtractFifteenSeconds(at date: Date = .now) {
        let remaining = max(0, remainingSeconds(at: date) - 15)
        activeDurationSeconds = max(0, currentDurationSeconds - 15)
        if isPaused { pausedRemainingSeconds = remaining }
        else { endsAt = date.addingTimeInterval(TimeInterval(remaining)) }
    }

    mutating func skip(at date: Date = .now) {
        endsAt = date
        pausedRemainingSeconds = nil
    }

    mutating func setBaseDuration(_ seconds: Int) {
        baseDurationSeconds = min(600, max(15, seconds))
    }
}

struct WorkoutSession: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var templateID: UUID?
    var templateName: String
    var templateVersion: Int
    var localDate: String
    var startedAt: Date
    var finishedAt: Date?
    var pausedAt: Date?
    var pausedSeconds = 0.0
    var notes = ""
    var exercises: [WorkoutExercise]
    var restTimer: WorkoutRestTimer? = nil
    /// Captured at start so changing the active program never reassigns a draft.
    var programID: UUID? = nil
    var scheduledTemplateID: UUID? = nil
    var wasScheduledWorkout: Bool? = nil
    var deletedAt: Date? = nil
    /// Manual targets captured at start; subsequent plan edits cannot rewrite a session.
    var targetMuscleIDs: [String]? = nil
    /// Optional, session-scoped dismissals. A dismissed suggestion never mutates
    /// the plan or a set and remains dismissed after restoring the draft.
    var declinedProgressionExerciseIDs: [UUID]? = nil
    var importedDateOnly: Bool? = nil

    /// The first exercise with planned work remaining. Supersets progress by
    /// round, so every member's set N is completed before set N+1 begins.
    var currentExerciseID: UUID? {
        var visitedSupersets = Set<UUID>()
        for exercise in exercises {
            if let groupID = exercise.supersetID {
                guard visitedSupersets.insert(groupID).inserted else { continue }
                let members = exercises.filter { $0.supersetID == groupID }
                let rounds = members.map { $0.sets.count }.max() ?? 0
                for round in 0..<rounds {
                    if let next = members.first(where: { $0.sets.indices.contains(round) && !$0.sets[round].completed }) {
                        return next.id
                    }
                }
            } else if exercise.sets.contains(where: { !$0.completed }) {
                return exercise.id
            }
        }
        return exercises.last?.id
    }
}

struct WorkoutProgram: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var templateIDs: [UUID] = []
    var rotationIndex = 0

    func scheduledTemplate(in templates: [WorkoutTemplate]) -> WorkoutTemplate? {
        guard !templateIDs.isEmpty else { return nil }
        let index = ((rotationIndex % templateIDs.count) + templateIDs.count) % templateIDs.count
        guard templateIDs.indices.contains(index) else { return nil }
        let id = templateIDs[index]
        return templates.first { $0.id == id }
    }
}

struct TrainingState: Codable {
    var exercises: [ExerciseDefinition] = []
    var templates: [WorkoutTemplate] = []
    var completedSessions: [WorkoutSession] = []
    var activeSession: WorkoutSession?
    var rotationIndex = 0
    /// Nil on older installations; LogbookStore migrates the legacy single rotation lazily.
    var programs: [WorkoutProgram]? = nil
    var activeProgramID: UUID? = nil
    var targetConfigurationVersion: Int? = nil
    var exerciseCatalogRevision: Int? = nil

    var availablePrograms: [WorkoutProgram] {
        if let programs, !programs.isEmpty { return programs }
        let legacyID = UUID(uuidString: "A989A0DF-8E57-4DEB-BB52-66B9BD039999") ?? UUID()
        return [WorkoutProgram(id: legacyID, name: "Program 1", templateIDs: templates.map(\.id), rotationIndex: rotationIndex)]
    }

    var activeProgram: WorkoutProgram? {
        let programs = availablePrograms
        return programs.first { $0.id == activeProgramID } ?? programs.first
    }

    var scheduledTemplate: WorkoutTemplate? {
        activeProgram?.scheduledTemplate(in: templates)
    }

    var visibleCompletedSessions: [WorkoutSession] {
        completedSessions.filter { $0.deletedAt == nil }
    }

    func recentlyDeletedSessions(asOf date: Date = .now) -> [WorkoutSession] {
        completedSessions.filter {
            guard let deletedAt = $0.deletedAt else { return false }
            let age = date.timeIntervalSince(deletedAt)
            return age >= 0 && age < 30 * 24 * 60 * 60
        }.sorted { ($0.deletedAt ?? .distantPast) > ($1.deletedAt ?? .distantPast) }
    }

    var personalRecordEvents: [WorkoutPersonalRecord] {
        let sessions = visibleCompletedSessions.sorted {
            ($0.finishedAt ?? $0.startedAt) < ($1.finishedAt ?? $1.startedAt)
        }
        var bestByExercise: [String: Double] = [:]
        var events: [WorkoutPersonalRecord] = []
        for session in sessions {
            var sessionBest: [String: (weight: Double, reps: Int, estimated: Double)] = [:]
            for exercise in session.exercises {
                guard (exercise.trackingMode ?? .weightAndReps) == .weightAndReps else { continue }
                for set in exercise.sets where set.completed {
                    guard let weight = set.weightKg, weight > 0, set.reps > 0 else { continue }
                    let estimate = weight * (1 + Double(set.reps) / 30)
                    if estimate > (sessionBest[exercise.exerciseID]?.estimated ?? 0) {
                        sessionBest[exercise.exerciseID] = (weight, set.reps, estimate)
                    }
                }
            }
            for (exerciseID, performance) in sessionBest.sorted(by: { $0.key < $1.key }) {
                guard let previousBest = bestByExercise[exerciseID] else {
                    bestByExercise[exerciseID] = performance.estimated
                    continue
                }
                if performance.estimated > previousBest {
                    events.append(WorkoutPersonalRecord(
                        sessionID: session.id,
                        exerciseID: exerciseID,
                        exerciseName: session.exercises.first(where: { $0.exerciseID == exerciseID })?.name ?? exerciseID,
                        date: session.finishedAt ?? session.startedAt,
                        weightKg: performance.weight,
                        reps: performance.reps,
                        estimatedOneRepMaxKg: performance.estimated,
                        previousBestKg: previousBest
                    ))
                    bestByExercise[exerciseID] = performance.estimated
                }
            }
        }
        return events
    }
}

struct WorkoutPersonalRecord: Identifiable, Hashable {
    var id: String { "\(sessionID.uuidString)-\(exerciseID)" }
    var sessionID: UUID
    var exerciseID: String
    var exerciseName: String
    var date: Date
    var weightKg: Double
    var reps: Int
    var estimatedOneRepMaxKg: Double
    var previousBestKg: Double
}

struct NutritionTargets: Codable, Hashable {
    var calories: Double?
    var protein: Double?
    var carbohydrates: Double?
    var fat: Double?
}

struct NutritionTargetSnapshot: Codable, Identifiable, Hashable {
    var id: String { effectiveDate }
    var effectiveDate: String
    var targets: NutritionTargets
}

enum FoodPortionUnit {
    static func isWholeItem(_ unit: String) -> Bool { ["each", "item", "items", "piece", "pieces", "whole item"].contains(unit.lowercased()) }
    static func label(_ unit: String) -> String { isWholeItem(unit) ? "Whole item" : (unit.lowercased() == "ml" ? "mL" : unit) }
    static func suffix(_ unit: String) -> String { isWholeItem(unit) ? "item" : (unit.lowercased() == "ml" ? "mL" : unit) }
    static func defaultAmount(_ unit: String) -> Double { ["g", "ml"].contains(unit.lowercased()) ? 100 : 1 }
}

struct FoodDefinition: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var basisAmount: Double = 100
    var basisUnit = "g"
    var calories: Double
    var protein: Double
    var carbohydrates: Double
    var fat: Double
    var source = "Manual"
    /// Only populated when the provider supplies a verified gram amount.
    var verifiedServingGrams: Double? = nil
    var barcode: String? = nil
    var sourceURL: String? = nil
    var isPersonal: Bool? = nil
    var archivedAt: Date? = nil

    func multiplier(for quantity: Double, unit: String) -> Double? {
        guard quantity.isFinite, quantity > 0, basisAmount.isFinite, basisAmount > 0 else { return nil }
        if unit.caseInsensitiveCompare(basisUnit) == .orderedSame || (FoodPortionUnit.isWholeItem(unit) && FoodPortionUnit.isWholeItem(basisUnit)) { return quantity / basisAmount }
        guard basisUnit.caseInsensitiveCompare("g") == .orderedSame else { return nil }
        let grams: Double
        switch unit.lowercased() {
        case "g", "gram", "grams": grams = quantity
        case "oz", "ounce", "ounces": grams = quantity * 28.349523125
        case "serving", "servings":
            guard let verifiedServingGrams, verifiedServingGrams.isFinite, verifiedServingGrams > 0 else { return nil }
            grams = quantity * verifiedServingGrams
        default: return nil
        }
        return grams / basisAmount
    }
}

struct MealSlot: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
}

struct FoodLog: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var foodID: String
    var foodName: String
    var mealID: UUID
    var mealName: String
    var date: String
    var quantity: Double
    var unit: String
    var calories: Double
    var protein: Double
    var carbohydrates: Double
    var fat: Double
    var confirmedAt: Date
    var deletedAt: Date? = nil
    var deletionOperationID: UUID? = nil
}

struct FoodRecipeIngredient: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var foodID: String
    var foodName: String
    var amount: Double
    var unit: String
    var calories: Double
    var protein: Double
    var carbohydrates: Double
    var fat: Double
}

struct FoodRecipe: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var ingredients: [FoodRecipeIngredient]
    var yieldAmount: Double
    var yieldUnit: String
    var updatedAt: Date = .now
    var deletedAt: Date? = nil

    private enum CodingKeys: String, CodingKey { case id, name, ingredients, yieldAmount, yieldUnit, updatedAt, deletedAt }

    init(id: String, name: String, ingredients: [FoodRecipeIngredient], yieldAmount: Double, yieldUnit: String, updatedAt: Date = .now, deletedAt: Date? = nil) {
        self.id = id
        self.name = name
        self.ingredients = ingredients
        self.yieldAmount = yieldAmount
        self.yieldUnit = yieldUnit
        self.updatedAt = updatedAt
        self.deletedAt = deletedAt
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decode(String.self, forKey: .id)
        name = try values.decode(String.self, forKey: .name)
        ingredients = try values.decode([FoodRecipeIngredient].self, forKey: .ingredients)
        yieldAmount = try values.decode(Double.self, forKey: .yieldAmount)
        yieldUnit = try values.decode(String.self, forKey: .yieldUnit)
        updatedAt = try values.decodeIfPresent(Date.self, forKey: .updatedAt) ?? .now
        deletedAt = try values.decodeIfPresent(Date.self, forKey: .deletedAt)
    }

    var total: NutritionTargets {
        NutritionTargets(
            calories: ingredients.reduce(0) { $0 + $1.calories },
            protein: ingredients.reduce(0) { $0 + $1.protein },
            carbohydrates: ingredients.reduce(0) { $0 + $1.carbohydrates },
            fat: ingredients.reduce(0) { $0 + $1.fat }
        )
    }
}

struct WaterLog: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var date: String
    var milliliters: Int
    var createdAt: Date = .now
    var deletedAt: Date? = nil

    private enum CodingKeys: String, CodingKey { case id, date, milliliters, createdAt, deletedAt }

    init(id: UUID = UUID(), date: String, milliliters: Int, createdAt: Date = .now, deletedAt: Date? = nil) {
        self.id = id
        self.date = date
        self.milliliters = milliliters
        self.createdAt = createdAt
        self.deletedAt = deletedAt
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        date = try values.decode(String.self, forKey: .date)
        milliliters = try values.decode(Int.self, forKey: .milliliters)
        createdAt = try values.decodeIfPresent(Date.self, forKey: .createdAt) ?? .now
        deletedAt = try values.decodeIfPresent(Date.self, forKey: .deletedAt)
    }
}

struct NutritionState: Codable {
    var targets = NutritionTargets(calories: nil, protein: nil, carbohydrates: nil, fat: nil)
    var foods: [FoodDefinition] = []
    // Three slots for a new plan; imported and user-created slots are preserved.
    var meals: [MealSlot] = [MealSlot(name: "Meal 1"), MealSlot(name: "Meal 2"), MealSlot(name: "Meal 3")]
    var archivedMeals: [MealSlot]? = nil
    /// Legacy meal identity to native slot; keeps renamed/removed reconciled slots stable.
    var importedMealIDs: [String: UUID]? = nil
    var logs: [FoodLog] = []
    var water: [WaterLog] = []
    /// Optional for backwards-compatible decoding of existing App Group files.
    var targetHistory: [NutritionTargetSnapshot]? = nil
    var favoriteFoodIDs: [String]? = nil
    var recipes: [FoodRecipe]? = nil
    var waterGoalMilliliters: Int? = nil
    var calorieTolerance: Double? = nil
}

struct SleepLog: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var wakeDate: String
    var bedtime: Date
    var wakeTime: Date
    var manualMinutes: Int?
    var isNap: Bool
    var qualityRating: Int?
    var deletedAt: Date?
    var durationOnly: Bool? = nil
    var isDurationOnly: Bool { durationOnly == true || importedDurationOnly == true }
    var importedDurationOnly: Bool? = nil
    var legacyQuality: String? = nil
    var durationMinutes: Int { manualMinutes ?? max(0, Int(wakeTime.timeIntervalSince(bedtime) / 60)) }

    private enum CodingKeys: String, CodingKey { case id, wakeDate, bedtime, wakeTime, manualMinutes, isNap, qualityRating, deletedAt, importedDurationOnly, legacyQuality, durationOnly }

    init(id: UUID = UUID(), wakeDate: String, bedtime: Date, wakeTime: Date, manualMinutes: Int? = nil, isNap: Bool = false, qualityRating: Int? = nil, deletedAt: Date? = nil) {
        self.id = id
        self.wakeDate = wakeDate
        self.bedtime = bedtime
        self.wakeTime = wakeTime
        self.manualMinutes = manualMinutes
        self.isNap = isNap
        self.qualityRating = qualityRating
        self.deletedAt = deletedAt
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        durationOnly = try values.decodeIfPresent(Bool.self, forKey: .durationOnly)
        importedDurationOnly = try values.decodeIfPresent(Bool.self, forKey: .importedDurationOnly)
        legacyQuality = try values.decodeIfPresent(String.self, forKey: .legacyQuality)
        wakeDate = try values.decode(String.self, forKey: .wakeDate)
        bedtime = try values.decode(Date.self, forKey: .bedtime)
        wakeTime = try values.decode(Date.self, forKey: .wakeTime)
        manualMinutes = try values.decodeIfPresent(Int.self, forKey: .manualMinutes)
        isNap = try values.decodeIfPresent(Bool.self, forKey: .isNap) ?? false
        qualityRating = try values.decodeIfPresent(Int.self, forKey: .qualityRating)
        deletedAt = try values.decodeIfPresent(Date.self, forKey: .deletedAt)
    }
}

struct WeightLog: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var date: String
    var kilograms: Double
    var deletedAt: Date? = nil

    private enum CodingKeys: String, CodingKey { case id, date, kilograms, deletedAt }

    init(id: UUID = UUID(), date: String, kilograms: Double, deletedAt: Date? = nil) {
        self.id = id
        self.date = date
        self.kilograms = kilograms
        self.deletedAt = deletedAt
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        date = try values.decode(String.self, forKey: .date)
        kilograms = try values.decode(Double.self, forKey: .kilograms)
        deletedAt = try values.decodeIfPresent(Date.self, forKey: .deletedAt)
    }
}

struct Supplement: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var schedule: String = "daily"
    var weekdays: [Int] = []
    var doseDescription: String? = nil
    var deletedAt: Date? = nil

    private enum CodingKeys: String, CodingKey { case id, name, schedule, weekdays, doseDescription, deletedAt }

    init(id: UUID = UUID(), name: String, schedule: String = "daily", weekdays: [Int] = [], doseDescription: String? = nil, deletedAt: Date? = nil) {
        self.id = id
        self.name = name
        self.schedule = schedule
        self.weekdays = weekdays
        self.doseDescription = doseDescription
        self.deletedAt = deletedAt
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try values.decode(String.self, forKey: .name)
        schedule = try values.decodeIfPresent(String.self, forKey: .schedule) ?? "daily"
        weekdays = try values.decodeIfPresent([Int].self, forKey: .weekdays) ?? []
        doseDescription = try values.decodeIfPresent(String.self, forKey: .doseDescription)
        deletedAt = try values.decodeIfPresent(Date.self, forKey: .deletedAt)
    }
}

struct SupplementDose: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var supplementID: UUID
    var supplementName: String
    var date: String
    var taken = false
    var explicitlyMarked = false
    var deletedAt: Date? = nil

    private enum CodingKeys: String, CodingKey { case id, supplementID, supplementName, date, taken, explicitlyMarked, deletedAt }

    init(id: UUID = UUID(), supplementID: UUID, supplementName: String, date: String, taken: Bool = false, explicitlyMarked: Bool = false, deletedAt: Date? = nil) {
        self.id = id
        self.supplementID = supplementID
        self.supplementName = supplementName
        self.date = date
        self.taken = taken
        self.explicitlyMarked = explicitlyMarked
        self.deletedAt = deletedAt
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        supplementID = try values.decode(UUID.self, forKey: .supplementID)
        supplementName = try values.decode(String.self, forKey: .supplementName)
        date = try values.decode(String.self, forKey: .date)
        taken = try values.decodeIfPresent(Bool.self, forKey: .taken) ?? false
        explicitlyMarked = try values.decodeIfPresent(Bool.self, forKey: .explicitlyMarked) ?? taken
        deletedAt = try values.decodeIfPresent(Date.self, forKey: .deletedAt)
    }
}

struct CheckInState: Codable {
    var sleep: [SleepLog] = []
    var weights: [WeightLog] = []
    var supplements: [Supplement] = []
    var doses: [SupplementDose] = []
    var sleepGoalMinutes = 480
}

struct SetupProgress: Codable, Equatable {
    var step = 0
    var completed = false
    var name = ""
    var objective = "General fitness"
    var calories = ""
    var protein = ""
    var carbohydrates = ""
    var fat = ""
    var trainingPreference = "Flexible"
    var workoutName = ""
    var nextWorkoutID: UUID? = nil
    var nextWorkoutProgramID: UUID? = nil
    var sleepHours = "8"
    var waterMilliliters = ""
    var weightUnit = "kg"
    var supplementName = ""

    static func existing(_ state: LogbookState) -> SetupProgress {
        var value = SetupProgress()
        let targets = state.nutritionTargets(on: LocalDay.string())
        value.calories = targets.calories.map { String($0) } ?? ""
        value.protein = targets.protein.map { String($0) } ?? ""
        value.carbohydrates = targets.carbohydrates.map { String($0) } ?? ""
        value.fat = targets.fat.map { String($0) } ?? ""
        value.sleepHours = String(Double(state.checkins.sleepGoalMinutes) / 60)
        value.waterMilliliters = state.nutrition.waterGoalMilliliters.map(String.init) ?? ""
        value.weightUnit = state.home.preferredWeightUnit
        return value
    }

    /// Revisit current preferences rather than replaying stale creation intents.
    static func revisiting(_ state: LogbookState) -> SetupProgress {
        guard var saved = state.setup else { return existing(state) }
        guard saved.completed else { return saved }
        // Completed setup uses step zero. A later Settings draft has its own
        // nonzero saved stage and must resume without losing pending edits.
        guard saved.step == 0 else { return saved }
        let current = existing(state)
        saved.calories = current.calories
        saved.protein = current.protein
        saved.carbohydrates = current.carbohydrates
        saved.fat = current.fat
        saved.sleepHours = current.sleepHours
        saved.waterMilliliters = current.waterMilliliters
        saved.weightUnit = current.weightUnit
        saved.workoutName = ""
        saved.supplementName = ""
        saved.nextWorkoutID = nil
        saved.nextWorkoutProgramID = nil
        saved.step = 2
        return saved
    }

    private var nutritionValidationMessage: String? {
        let fields = [("Calories", calories), ("Protein", protein), ("Carbohydrates", carbohydrates), ("Fat", fat)]
        for (title, value) in fields where !value.isEmpty {
            guard let number = Double(value), number.isFinite, number >= 0, number < Double(Int.max) else {
                return "\(title) must be a positive number or left blank."
            }
        }
        return nil
    }

    private var wellbeingValidationMessage: String? {
        guard let hours = Double(sleepHours), hours.isFinite, hours > 0, hours <= 24 else {
            return "Sleep should be between 0 and 24 hours."
        }
        if !waterMilliliters.isEmpty {
            guard let water = Int(waterMilliliters), (1...10000).contains(water) else {
                return "Hydration should be between 1 and 10,000 mL."
            }
        }
        return nil
    }

    var validationMessage: String? {
        nutritionValidationMessage ?? wellbeingValidationMessage
    }

    func validationMessage(forStep step: Int) -> String? {
        switch step {
        case 3: nutritionValidationMessage
        case 5: wellbeingValidationMessage
        case 8: validationMessage
        default: nil
        }
    }

}

struct LegacyImportArchive: Codable, Identifiable {
    var id: String
    var importedAt: Date
    var data: Data
    var notes: [String]
}

enum TrainingIntention: String, Codable, CaseIterable { case undecided, training, rest }
struct DailyPlan: Codable, Equatable {
    var intention: TrainingIntention
    var templateID: UUID?
}
struct DailyJournal: Codable {
    var enabled = true
    var presentedDays: Set<String> = []
    var plans: [String: DailyPlan] = [:]
}

struct LogbookState: Codable {
    var dailyJournal: DailyJournal? = nil
    var legacyImports: [LegacyImportArchive]? = nil
    var schemaVersion = 1
    var setup: SetupProgress? = nil
    var home = HomeState()
    var training = TrainingState()
    var nutrition = NutritionState()
    var checkins = CheckInState()
    var notificationsEnabled = false
    var nutritionReminderTime: String? = nil
    var trainingReminderTime: String? = nil
    var sleepReminderTime: String? = nil
    var weightReminderTime: String? = nil
    var supplementReminderTime: String? = nil
    var lastModified = Date.now

    static var empty: LogbookState { LogbookState() }

    var profileFirstName: String? {
        guard let first = setup?.name.split(whereSeparator: { $0.isWhitespace }).first,
              first.contains(where: { $0.isLetter }) else { return nil }
        return String(first)
    }

    var dashboardTitle: String {
        profileFirstName.map { "\($0)'s Logbook" } ?? "Logbook"
    }


    func nutritionTotals(on date: String) -> NutritionTargets {
        let day = nutrition.logs.filter { $0.date == date && $0.deletedAt == nil }
        guard !day.isEmpty else { return NutritionTargets(calories: nil, protein: nil, carbohydrates: nil, fat: nil) }
        return NutritionTargets(
            calories: day.reduce(0) { $0 + $1.calories },
            protein: day.reduce(0) { $0 + $1.protein },
            carbohydrates: day.reduce(0) { $0 + $1.carbohydrates },
            fat: day.reduce(0) { $0 + $1.fat }
        )
    }

    func nutritionTargets(on date: String) -> NutritionTargets {
        nutrition.targetHistory?
            .filter { $0.effectiveDate <= date }
            .max { $0.effectiveDate < $1.effectiveDate }?.targets ?? nutrition.targets
    }

    enum NutritionAdherence: Equatable {
        case unlogged
        case noTargets
        case belowGoal
        case aboveGoal
        case onTarget
    }

    func nutritionAdherence(on date: String, tolerance: Double? = nil) -> NutritionAdherence {
        let logs = nutrition.logs.filter { $0.date == date && $0.deletedAt == nil }
        guard !logs.isEmpty else { return .unlogged }
        let targets = nutritionTargets(on: date)
        guard let calorieGoal = targets.calories, calorieGoal > 0 else { return .noTargets }
        let totals = nutritionTotals(on: date)
        let toleranceFraction = min(0.5, max(0, tolerance ?? nutrition.calorieTolerance ?? 0.05))
        let calories = totals.calories ?? 0
        guard calories >= calorieGoal * (1 - toleranceFraction) else { return .belowGoal }
        guard calories <= calorieGoal * (1 + toleranceFraction) else { return .aboveGoal }
        if let proteinGoal = targets.protein, (totals.protein ?? 0) < proteinGoal { return .belowGoal }
        return .onTarget
    }

    func nutritionOnTargetStreak(asOf date: Date = .now) -> Int {
        let activeLoggedDays = Set(nutrition.logs.filter { $0.deletedAt == nil }.map(\.date)).count
        guard activeLoggedDays > 0 else { return 0 }
        var cursor = date
        if nutritionAdherence(on: LocalDay.string(cursor)) == .unlogged,
           let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: cursor) {
            cursor = yesterday
        }
        var streak = 0
        for _ in 0..<activeLoggedDays {
            guard nutritionAdherence(on: LocalDay.string(cursor)) == .onTarget else { break }
            streak += 1
            guard let previousDay = Calendar.current.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previousDay
        }
        return streak
    }
}

enum LogbookRoute: Hashable {
    case training, food, history, historyDate(String), checkins, settings
}

enum FoodNavigationFocus: Equatable {
    case meal(UUID)
    case meals
    case addFood
    case water
    case adherence
    case targets
}

enum CheckInSection: String, Hashable {
    case sleep, weight, supplements
}

enum LocalDay {
    static var formatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .iso8601)
        formatter.locale = Locale(identifier: "en_CA_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }

    static func string(_ date: Date = .now) -> String { formatter.string(from: date) }
}
