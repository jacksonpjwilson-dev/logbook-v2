import SwiftUI

/// Resolution-independent tracing of the bundled Midnight Glass composition.
/// Normalized control points retain the upper left lobe and two sweeping bands.
struct MidnightGlassWallpaper: View {
    var body: some View {
        GeometryReader { geometry in
            let w = geometry.size.width, h = geometry.size.height
            ZStack {
                Color(hex: "#030E1D")
                Path { p in
                    p.move(to: .zero); p.addLine(to: CGPoint(x: w * 0.78, y: 0))
                    p.addCurve(to: CGPoint(x: 0, y: h * 0.39), control1: CGPoint(x: w * 0.75, y: h * 0.19), control2: CGPoint(x: w * 0.35, y: h * 0.33))
                    p.closeSubpath()
                }.fill(LinearGradient(colors: [Color(hex: "#061426"), Color(hex: "#173858"), Color(hex: "#85BAEE")], startPoint: .topLeading, endPoint: .bottomTrailing))
                upperCurve(w, h).stroke(LinearGradient(colors: [Color(hex: "#496F99"), Color(hex: "#C2E5FF"), Color(hex: "#4A83BC")], startPoint: .topTrailing, endPoint: .bottomLeading), lineWidth: 1.2)
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.59))
                    p.addCurve(to: CGPoint(x: w, y: h * 0.22), control1: CGPoint(x: w * 0.30, y: h * 0.38), control2: CGPoint(x: w * 0.76, y: h * 0.27))
                    p.addLine(to: CGPoint(x: w, y: h * 0.64))
                    p.addCurve(to: CGPoint(x: 0, y: h * 0.81), control1: CGPoint(x: w * 0.70, y: h * 0.73), control2: CGPoint(x: w * 0.25, y: h * 0.76))
                    p.closeSubpath()
                }.fill(LinearGradient(colors: [Color(hex: "#366DAD"), Color(hex: "#0C2340"), Color(hex: "#071426")], startPoint: .topLeading, endPoint: .bottomTrailing))
                middleCurve(w, h).stroke(Color(hex: "#5496D5").opacity(0.25), lineWidth: 8)
                middleCurve(w, h).stroke(LinearGradient(colors: [Color(hex: "#D2F1FF"), Color(hex: "#77B2EF"), Color(hex: "#C5EFFF")], startPoint: .bottomLeading, endPoint: .topTrailing), lineWidth: 1.2)
                RadialGradient(colors: [Color(hex: "#3C9CF0").opacity(0.7), .clear], center: UnitPoint(x: 0, y: 0.79), startRadius: 0, endRadius: w * 0.32)
                lowerCurve(w, h).stroke(LinearGradient(colors: [Color(hex: "#C7F2FF"), Color(hex: "#4F8BC5"), Color(hex: "#102C4D")], startPoint: .leading, endPoint: .trailing), lineWidth: 1.4)
            }
        }.clipped().allowsHitTesting(false).accessibilityHidden(true)
    }
    private func upperCurve(_ w: CGFloat, _ h: CGFloat) -> Path {
        Path { p in p.move(to: CGPoint(x: w * 0.78, y: 0)); p.addCurve(to: CGPoint(x: 0, y: h * 0.39), control1: CGPoint(x: w * 0.75, y: h * 0.19), control2: CGPoint(x: w * 0.35, y: h * 0.33)) }
    }
    private func middleCurve(_ w: CGFloat, _ h: CGFloat) -> Path {
        Path { p in p.move(to: CGPoint(x: 0, y: h * 0.59)); p.addCurve(to: CGPoint(x: w, y: h * 0.22), control1: CGPoint(x: w * 0.30, y: h * 0.38), control2: CGPoint(x: w * 0.76, y: h * 0.27)) }
    }
    private func lowerCurve(_ w: CGFloat, _ h: CGFloat) -> Path {
        Path { p in p.move(to: CGPoint(x: 0, y: h * 0.81)); p.addCurve(to: CGPoint(x: w, y: h * 0.64), control1: CGPoint(x: w * 0.25, y: h * 0.76), control2: CGPoint(x: w * 0.70, y: h * 0.73)) }
    }
}
