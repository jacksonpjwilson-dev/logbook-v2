import SwiftUI

struct TrackingCalendarCell: View {
    let date: Date
    let status: DayTracking
    let palette: ThemePalette
    let height: CGFloat
    var selected = false
    private let symbols = ["fork.knife", "pills.fill", "scalemass.fill", "moon.fill"]
    private var blue: Color { Color(red: 0.13, green: 0.36, blue: 0.70) }
    var body: some View {
        GeometryReader { geometry in
            let narrow = geometry.size.width < 40
            let fontSize: CGFloat = height >= 40 ? 14 : height >= 27 ? 10 : 8
            let spacing: CGFloat = height >= 27 ? 3 : 1
            let vertical = (max(14, height) - fontSize * 1.2 - spacing - (narrow ? 1 : 0)) / (narrow ? 2 : 1)
            let horizontal = narrow ? (geometry.size.width - 3) / 2 : (geometry.size.width - 10) / 4
            let side = max(4, min(11, min(horizontal, vertical)))
            VStack(spacing: spacing) {
                Text(date.formatted(.dateTime.day())).font(.system(size: fontSize, weight: .semibold, design: .rounded).monospacedDigit())
                    .foregroundStyle(status.workoutCount > 0 ? Color.white : palette.textColor.opacity(status.isFuture ? 0.55 : 1))
                if narrow {
                    VStack(spacing: 1) {
                        HStack(spacing: 1) { indicator(0, side: side); indicator(1, side: side) }
                        HStack(spacing: 1) { indicator(2, side: side); indicator(3, side: side) }
                    }
                } else {
                    HStack(spacing: 2) { ForEach(0..<4, id: \.self) { indicator($0, side: side) } }
                }
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minHeight: max(14, height), maxHeight: max(14, height))
        .background(status.workoutCount > 0 ? blue : palette.textColor.opacity(0.05), in: RoundedRectangle(cornerRadius: 6))
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(selected ? (status.workoutCount > 0 ? Color.white : palette.accentColor) : Color.clear, lineWidth: 1.5))
        .accessibilityHidden(true)
    }
    private func indicator(_ index: Int, side: CGFloat) -> some View {
        let complete = status.indicators[index]
        return Image(systemName: symbols[index])
            .font(.system(size: side * 0.65, weight: .semibold))
            .foregroundStyle(complete ? Color(red: 0.02, green: 0.20, blue: 0.13) : status.workoutCount > 0 ? Color.white.opacity(0.75) : palette.mutedColor)
            .frame(width: side, height: side)
            .background(complete ? Color(red: 0.20, green: 0.82, blue: 0.52) : palette.textColor.opacity(0.05), in: RoundedRectangle(cornerRadius: 2))
            .overlay(RoundedRectangle(cornerRadius: 2).stroke(complete ? Color.clear : status.workoutCount > 0 ? Color.white.opacity(0.60) : palette.mutedColor.opacity(0.55), lineWidth: 0.7))
    }
}
