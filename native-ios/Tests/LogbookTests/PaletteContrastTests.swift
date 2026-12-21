import XCTest
@testable import Logbook

final class PaletteContrastTests: XCTestCase {
    func testTextActionsAndSemanticColorsAcrossWallpaperExtremes() {
        for theme in LogbookTheme.allCases {
            let palette = theme.palette
            for surface in palette.protectedSurfaces {
                for color in [palette.text, palette.muted, palette.accent] {
                    XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(palette.readable(color), surface), 4.5, "\(theme.rawValue): \(color) over \(surface)")
                }
                for area in [LogbookArea.training, .food, .progress, .recovery, .hydration, .weight, .supplements] {
                    XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(palette.readable(area.accentHex(light: palette.light)), surface), 4.5, theme.rawValue)
                    XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(area.onAccentHex(palette), palette.readable(palette.accented(for: area.section).accent)), 4.5, "\(theme.rawValue): semantic primary-button text")
                }
                let track = palette.trackHex
                XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(track, surface), 3, theme.rawValue)
            }
            let action = palette.readable(palette.accent)
            XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(PaletteContrast.foreground(palette.onAccent, on: [action]), action), 4.5, theme.rawValue)
        }
    }
    func testSectionAccentsPreserveThemeMaterialsAndReadableLabelsForEveryTheme() {
        for theme in LogbookTheme.allCases {
            for section in LogbookSection.allCases {
                let original = theme.palette
                let tinted = original.accented(for: section)
                XCTAssertEqual(tinted.surface, original.surface, "\(theme): \(section)")
                XCTAssertEqual(tinted.text, original.text)
                XCTAssertEqual(tinted.muted, original.muted)
                XCTAssertEqual(tinted.trackHex, original.trackHex)
                XCTAssertEqual(tinted.materialAccent, original.accent)
                XCTAssertEqual(tinted.accented(for: section).surface, tinted.surface, "Materials must not compound in nested panels")
                for surface in tinted.protectedSurfaces {
                    for text in [tinted.readable(tinted.text), tinted.readable(tinted.muted), tinted.readable(tinted.accent), original.readable(original.text), original.readable(original.muted)] {
                        XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(text, surface), 4.5, "\(theme): \(section), \(text) on \(surface)")
                    }
                    XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(tinted.trackHex, surface), 3, "Chart tracks retain contrast")
                }
                XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(PaletteContrast.foreground(tinted.onAccent, on: [tinted.readable(tinted.accent)]), tinted.readable(tinted.accent)), 4.5)
            }
        }
        XCTAssertNotEqual(LogbookTheme.midnightLuxe.palette.accented(for: .sleep).surface, LogbookTheme.midnightGlass.palette.accented(for: .sleep).surface)
        XCTAssertNotEqual(LogbookTheme.defaultTheme.palette.semanticHex(.sleep), LogbookTheme.defaultTheme.palette.semanticHex(.training))
        let pages = HomeState.defaultPages
        XCTAssertNil(pages[0].visualSection, "Daily combines section colours")
        XCTAssertEqual(pages[1].visualSection, .training)
        XCTAssertEqual(pages[2].visualSection, .food)
        XCTAssertNil(pages[3].visualSection, "History mixes analytics, achievements and nutrition accents")
    }

    func testEmptyProgressAndCalendarStatesRemainDistinct() {
        XCTAssertEqual(WidgetProgress.fraction(0, goal: 2000), 0)
        XCTAssertEqual(WidgetProgress.fraction(450, goal: 2000), 0.225)
        XCTAssertEqual(WidgetProgress.fraction(2500, goal: 2000), 1)
        XCTAssertEqual(WidgetProgress.fraction(450, goal: nil), 0)
        XCTAssertEqual(WidgetProgress.fraction(-10, goal: 2000), 0)
        XCTAssertEqual(WidgetProgress.fraction(10, goal: 0), 0)
        for theme in LogbookTheme.allCases {
            let palette = theme.palette
            for completed in [false, true] {
                let color = palette.trackingIconHex(completed: completed, future: false, workoutCompleted: true)
                XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(color, "#215CB2"), 3)
            }
            XCTAssertNotEqual(palette.trackingIconHex(completed: false, future: false, workoutCompleted: false), palette.trackingIconHex(completed: false, future: true, workoutCompleted: false))
            XCTAssertNotEqual(palette.semanticHex(.food), palette.semanticHex(.hydration))
            XCTAssertNotEqual(palette.semanticHex(.food), palette.semanticHex(.sleep))
        }
        XCTAssertLessThan(LogbookTheme.monochrome.palette.semanticChroma, LogbookTheme.neonGradient.palette.semanticChroma)
    }

    func testCocoaWallpaperChromeRemainsIndependentOfLightCardTypography() throws {
        let palette = LogbookTheme.cocoa.palette
        let footer = try XCTUnwrap(palette.wallpaperFooterText)
        XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(footer, "#6E4938"), 4.5)
        XCTAssertTrue(palette.needsWallpaperControlProtection)
        XCTAssertNotEqual(palette.text, footer, "Light cards retain their dark neutral typography")
        XCTAssertFalse(LogbookTheme.defaultTheme.palette.needsWallpaperControlProtection)
        XCTAssertFalse(LogbookTheme.blueprint.palette.needsWallpaperControlProtection)
    }

    func testReferenceContrastAndExistingReadableColor() {
        XCTAssertEqual(PaletteContrast.ratio("#FFFFFF", "#000000"), 21, accuracy: 0.00001)
        XCTAssertEqual(PaletteContrast.foreground("#123456", on: ["#FFFFFF"]), "#123456")
        XCTAssertEqual(PaletteContrast.composite("#000000", over: "#FFFFFF", opacity: 0), "#FFFFFF")
    }
}
