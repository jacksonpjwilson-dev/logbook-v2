import SwiftUI

/// Resolution-independent tracing of the bundled Midnight Glass composition.
/// Normalized control points retain the upper left lobe and two sweeping bands.
struct MidnightGlassWallpaper: View {
    var body: some View {
        GeometryReader { geometry in
            let scale = max(geometry.size.width / 1206, geometry.size.height / 2622)
            let w = 1206 * scale, h = 2622 * scale
            ZStack {
                Color(hex: "#030E1D")
                Path { p in
                    p.move(to: .zero); p.addLine(to: CGPoint(x: w * 0.78, y: 0))
                    p.addCurve(to: CGPoint(x: 0, y: h * 0.39), control1: CGPoint(x: w * 0.75, y: h * 0.19), control2: CGPoint(x: w * 0.35, y: h * 0.33))
                    p.closeSubpath()
                }.fill(LinearGradient(colors: [Color(hex: "#061426"), Color(hex: "#173858"), Color(hex: "#4978A7"), Color(hex: "#9BC4EA")], startPoint: UnitPoint(x: 0, y: 0.03), endPoint: UnitPoint(x: 0.78, y: 0.10)))
                upperCurve(w, h).stroke(Color(hex: "#7EBBF3").opacity(0.75), lineWidth: w * 0.025).blur(radius: w * 0.020)
                upperCurve(w, h).stroke(LinearGradient(colors: [Color(hex: "#496F99"), Color(hex: "#C2E5FF"), Color(hex: "#4A83BC")], startPoint: .topTrailing, endPoint: .bottomLeading), lineWidth: 1.8)
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.59))
                    p.addCurve(to: CGPoint(x: w, y: h * 0.22), control1: CGPoint(x: w * 0.30, y: h * 0.38), control2: CGPoint(x: w * 0.76, y: h * 0.27))
                    p.addLine(to: CGPoint(x: w, y: h * 0.64))
                    p.addCurve(to: CGPoint(x: 0, y: h * 0.81), control1: CGPoint(x: w * 0.70, y: h * 0.73), control2: CGPoint(x: w * 0.25, y: h * 0.76))
                    p.closeSubpath()
                }.fill(LinearGradient(colors: [Color(hex: "#366DAD"), Color(hex: "#0C2340"), Color(hex: "#071426")], startPoint: .topLeading, endPoint: .bottomTrailing))
                middleCurve(w, h).stroke(Color(hex: "#76BBFF").opacity(0.65), lineWidth: w * 0.025).blur(radius: w * 0.020)
                middleCurve(w, h).stroke(LinearGradient(colors: [Color(hex: "#D2F1FF"), Color(hex: "#77B2EF"), Color(hex: "#C5EFFF")], startPoint: .bottomLeading, endPoint: .topTrailing), lineWidth: 1.2)
                secondaryCurve(w, h).stroke(Color(hex: "#355E8C").opacity(0.65), lineWidth: 2)
                RadialGradient(stops: [.init(color: Color(hex: "#D0F3FF").opacity(0.95), location: 0), .init(color: Color(hex: "#3C9CF0").opacity(0.7), location: 0.12), .init(color: .clear, location: 1)], center: UnitPoint(x: 0.015, y: 0.80), startRadius: 0, endRadius: w * 0.29)
                lowerCurve(w, h).stroke(Color(hex: "#60ADFC").opacity(0.8), lineWidth: w * 0.025).blur(radius: w * 0.017)
                lowerCurve(w, h).stroke(LinearGradient(colors: [Color(hex: "#C7F2FF"), Color(hex: "#4F8BC5"), Color(hex: "#102C4D")], startPoint: .leading, endPoint: .trailing), lineWidth: 1.4)
            }.frame(width: w, height: h).position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }.clipped().allowsHitTesting(false).accessibilityHidden(true)
    }
    private func upperCurve(_ w: CGFloat, _ h: CGFloat) -> Path {
        Path { p in p.move(to: CGPoint(x: w * 0.78, y: 0)); p.addCurve(to: CGPoint(x: 0, y: h * 0.39), control1: CGPoint(x: w * 0.75, y: h * 0.19), control2: CGPoint(x: w * 0.35, y: h * 0.33)) }
    }
    private func middleCurve(_ w: CGFloat, _ h: CGFloat) -> Path {
        Path { p in p.move(to: CGPoint(x: 0, y: h * 0.59)); p.addCurve(to: CGPoint(x: w, y: h * 0.22), control1: CGPoint(x: w * 0.30, y: h * 0.38), control2: CGPoint(x: w * 0.76, y: h * 0.27)) }
    }
    private func secondaryCurve(_ w: CGFloat, _ h: CGFloat) -> Path {
        Path { p in p.move(to: CGPoint(x: 0, y: h * 0.64)); p.addCurve(to: CGPoint(x: w, y: h * 0.245), control1: CGPoint(x: w * 0.30, y: h * 0.41), control2: CGPoint(x: w * 0.76, y: h * 0.29)) }
    }
    private func lowerCurve(_ w: CGFloat, _ h: CGFloat) -> Path {
        Path { p in p.move(to: CGPoint(x: 0, y: h * 0.81)); p.addCurve(to: CGPoint(x: w, y: h * 0.64), control1: CGPoint(x: w * 0.25, y: h * 0.76), control2: CGPoint(x: w * 0.70, y: h * 0.73)) }
    }
}
