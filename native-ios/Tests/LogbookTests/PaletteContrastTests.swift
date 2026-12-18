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
                    XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(area.onAccentHex(palette), palette.tinted(for: area.section).readable(palette.tinted(for: area.section).accent)), 4.5, "\(theme.rawValue): semantic primary-button text")
                }
                let track = palette.trackHex
                XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(track, surface), 3, theme.rawValue)
            }
            let action = palette.readable(palette.accent)
            XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(PaletteContrast.foreground(palette.onAccent, on: [action]), action), 4.5, theme.rawValue)
        }
    }
    func testSectionTintsKeepExistingAndDerivedLabelsReadableForEveryTheme() {
        for theme in LogbookTheme.allCases {
            for section in LogbookSection.allCases {
                let original = theme.palette
                let tinted = original.tinted(for: section)
                XCTAssertNotEqual(tinted.surface, original.surface, "\(theme): \(section)")
                XCTAssertEqual(tinted.tinted(for: section).surface, tinted.surface, "Tint must not compound in nested panels")
                for surface in tinted.protectedSurfaces {
                    for text in [tinted.readable(tinted.text), tinted.readable(tinted.muted), tinted.readable(tinted.accent), original.readable(original.text), original.readable(original.muted)] {
                        XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(text, surface), 4.5, "\(theme): \(section), \(text) on \(surface)")
                    }
                    XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(tinted.trackHex, surface), 3, "Chart tracks retain contrast")
                }
                XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(PaletteContrast.foreground(tinted.onAccent, on: [tinted.readable(tinted.accent)]), tinted.readable(tinted.accent)), 4.5)
            }
        }
        XCTAssertNotEqual(LogbookTheme.midnightLuxe.palette.tinted(for: .sleep).surface, LogbookTheme.midnightGlass.palette.tinted(for: .sleep).surface)
        XCTAssertNotEqual(LogbookTheme.defaultTheme.palette.tinted(for: .sleep).surface, LogbookTheme.defaultTheme.palette.tinted(for: .training).surface)
        let pages = HomeState.defaultPages
        XCTAssertNil(pages[0].visualSection, "Daily combines section colours")
        XCTAssertEqual(pages[1].visualSection, .training)
        XCTAssertEqual(pages[2].visualSection, .food)
        XCTAssertEqual(pages[3].visualSection, .progress)
    }

    func testReferenceContrastAndExistingReadableColor() {
        XCTAssertEqual(PaletteContrast.ratio("#FFFFFF", "#000000"), 21, accuracy: 0.00001)
        XCTAssertEqual(PaletteContrast.foreground("#123456", on: ["#FFFFFF"]), "#123456")
        XCTAssertEqual(PaletteContrast.composite("#000000", over: "#FFFFFF", opacity: 0), "#FFFFFF")
    }
}
