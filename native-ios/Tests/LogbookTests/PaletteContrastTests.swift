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
                    XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(area.onAccentHex(palette), palette.readable(area.accentHex(light: palette.light))), 4.5, "\(theme.rawValue): semantic primary-button text")
                }
                let track = palette.trackHex
                XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(track, surface), 3, theme.rawValue)
            }
            let action = palette.readable(palette.accent)
            XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(PaletteContrast.foreground(palette.onAccent, on: [action]), action), 4.5, theme.rawValue)
        }
    }
    func testReferenceContrastAndExistingReadableColor() {
        XCTAssertEqual(PaletteContrast.ratio("#FFFFFF", "#000000"), 21, accuracy: 0.00001)
        XCTAssertEqual(PaletteContrast.foreground("#123456", on: ["#FFFFFF"]), "#123456")
        XCTAssertEqual(PaletteContrast.composite("#000000", over: "#FFFFFF", opacity: 0), "#FFFFFF")
    }
}
