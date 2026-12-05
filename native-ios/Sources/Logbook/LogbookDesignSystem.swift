import SwiftUI
import UIKit

// Semantic accents supplement each theme's palette; primary text stays theme-controlled.
enum LogbookArea {
    case training, food, progress, recovery, hydration
    func accent(_ palette: ThemePalette) -> Color {
        switch self {
        case .training: palette.light ? Color(hex: "#2869A7") : Color(hex: "#A6CEFF")
        case .food: palette.light ? Color(hex: "#167860") : Color(hex: "#8DE6CA")
        case .progress: palette.light ? Color(hex: "#926A23") : Color(hex: "#E8CA87")
        case .recovery: palette.light ? Color(hex: "#7154A0") : Color(hex: "#CCB8EF")
        case .hydration: palette.light ? Color(hex: "#16788D") : Color(hex: "#8DDDF2")
        }
    }
}

struct LogbookPanel: View {
    let palette: ThemePalette
    var radius: CGFloat = 22
    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(palette.surfaceColor.opacity(palette.light ? 0.50 : 0.66)))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous)
                .stroke(palette.textColor.opacity(palette.light ? 0.10 : 0.18), lineWidth: 0.75))
    }
}

struct LogbookPageHero: View {
    let title: String
    let subtitle: String
    let symbol: String
    let area: LogbookArea
    @EnvironmentObject private var store: LogbookStore
    var body: some View {
        let palette = store.state.home.theme.palette
        HStack(spacing: 16) {
            Image(systemName: symbol).font(.system(size: 30, weight: .medium))
                .foregroundStyle(area.accent(palette))
                .frame(width: 62, height: 62)
                .background(area.accent(palette).opacity(0.13), in: RoundedRectangle(cornerRadius: 20))
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.system(size: 27, weight: .bold, design: .rounded))
                Text(subtitle).font(.subheadline).foregroundStyle(palette.mutedColor)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(palette.textColor)
        .padding(.vertical, 12)
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .accessibilityElement(children: .combine)
    }
}

struct MuscleGroupGraphic: View {
    let muscles: [String]
    let accent: Color
    private func contains(_ terms: [String]) -> Bool {
        muscles.contains { muscle in terms.contains { muscle.localizedCaseInsensitiveContains($0) } }
    }
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            ZStack {
                Circle().fill(accent.opacity(0.15)).frame(width: width * 0.6)
                Path { p in
                    p.addEllipse(in: CGRect(x: width * 0.42, y: height * 0.03, width: width * 0.16, height: height * 0.15))
                    p.move(to: CGPoint(x: width * 0.34, y: height * 0.23))
                    p.addQuadCurve(to: CGPoint(x: width * 0.66, y: height * 0.23), control: CGPoint(x: width * 0.5, y: height * 0.15))
                    p.addLine(to: CGPoint(x: width * 0.76, y: height * 0.55))
                    p.addLine(to: CGPoint(x: width * 0.67, y: height * 0.58))
                    p.addLine(to: CGPoint(x: width * 0.61, y: height * 0.38))
                    p.addLine(to: CGPoint(x: width * 0.60, y: height * 0.56))
                    p.addLine(to: CGPoint(x: width * 0.64, y: height * 0.94))
                    p.addLine(to: CGPoint(x: width * 0.53, y: height * 0.94))
                    p.addLine(to: CGPoint(x: width * 0.5, y: height * 0.66))
                    p.addLine(to: CGPoint(x: width * 0.47, y: height * 0.94))
                    p.addLine(to: CGPoint(x: width * 0.36, y: height * 0.94))
                    p.addLine(to: CGPoint(x: width * 0.40, y: height * 0.56))
                    p.addLine(to: CGPoint(x: width * 0.39, y: height * 0.38))
                    p.addLine(to: CGPoint(x: width * 0.33, y: height * 0.58))
                    p.addLine(to: CGPoint(x: width * 0.24, y: height * 0.55))
                    p.closeSubpath()
                }.fill(accent.opacity(0.30))
                if contains(["chest", "back", "lat", "core", "ab"]) {
                    RoundedRectangle(cornerRadius: 6).fill(accent.opacity(0.85))
                        .frame(width: width * 0.23, height: height * 0.20)
                        .position(x: width * 0.5, y: height * 0.36)
                }
                if contains(["arm", "bicep", "tricep", "shoulder"]) {
                    ForEach([0.33, 0.67], id: \.self) { x in
                        Capsule().fill(accent.opacity(0.85)).frame(width: width * 0.075, height: height * 0.23)
                            .rotationEffect(.degrees(x < 0.5 ? 18 : -18))
                            .position(x: width * x, y: height * 0.38)
                    }
                }
                if contains(["leg", "quad", "hamstring", "calf", "calves", "glute"]) {
                    ForEach([0.44, 0.56], id: \.self) { x in
                        Capsule().fill(accent.opacity(0.85)).frame(width: width * 0.08, height: height * 0.29)
                            .position(x: width * x, y: height * 0.73)
                    }
                }
            }
        }
        .accessibilityLabel(muscles.isEmpty ? "Workout overview" : "Muscle groups: \(muscles.joined(separator: ", "))")
    }
}

private struct LogbookPageStyle: ViewModifier {
    @EnvironmentObject private var store: LogbookStore
    let area: LogbookArea
    func body(content: Content) -> some View {
        let palette = store.state.home.theme.palette
        content
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(ThemeBackdrop(theme: store.state.home.theme))
            .foregroundStyle(palette.textColor)
            .tint(area.accent(palette))
            .toolbar(.visible, for: .navigationBar)
            .toolbarBackground(.hidden, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
            .contentMargins(.top, 8, for: .scrollContent)
            .environment(\.defaultMinListRowHeight, 44)
    }
}

extension View {
    func logbookPageStyle(_ area: LogbookArea) -> some View { modifier(LogbookPageStyle(area: area)) }
    func logbookCardRow(_ palette: ThemePalette) -> some View {
        padding(14)
            .background(LogbookPanel(palette: palette, radius: 18))
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
    }
}

struct ProfileSettingsScreen: View {
    @EnvironmentObject private var store: LogbookStore
    var body: some View {
        Form {
            Section("Personalization") {
                TextField("First name", text: Binding(get: { store.state.setup?.name ?? "" }, set: store.updateProfileName))
                    .textContentType(.givenName)
                    .autocorrectionDisabled()
                    .accessibilityIdentifier("profile-first-name")
                Text(store.state.dashboardTitle).font(.headline)
                Text("Your first name appears on all four dashboard pages. Leave it blank to use Logbook.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Your profile")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SleepTimelineCard: View {
    let records: [SleepLog]
    let goalMinutes: Int
    let palette: ThemePalette
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "moon.stars.fill").font(.system(size: 30)).foregroundStyle(LogbookArea.recovery.accent(palette))
                VStack(alignment: .leading, spacing: 3) {
                    Text(records.isEmpty ? "Make space for rest" : duration(records.reduce(0) { $0 + $1.durationMinutes })).font(.title2.bold())
                    Text("Goal · \(duration(goalMinutes))").font(.subheadline).foregroundStyle(palette.mutedColor)
                }
            }
            if records.isEmpty {
                Text("Record bedtime and wake time below. Overnight sleep and naps remain separate.").font(.subheadline).foregroundStyle(palette.mutedColor)
            } else {
                ForEach(records) { record in
                    VStack(alignment: .leading, spacing: 7) {
                        HStack {
                            Text(record.isNap ? "Nap" : "Overnight").font(.caption.weight(.semibold))
                            Spacer()
                            Text(duration(record.durationMinutes)).font(.caption.monospacedDigit())
                        }
                        GeometryReader { geometry in
                            Capsule().fill(LogbookArea.recovery.accent(palette).opacity(0.16))
                            Capsule().fill(LogbookArea.recovery.accent(palette).gradient)
                                .frame(width: geometry.size.width * min(1, Double(record.durationMinutes) / Double(max(1, goalMinutes))))
                        }.frame(height: 12)
                        HStack {
                            Label(record.bedtime.formatted(date: .omitted, time: .shortened), systemImage: "moon")
                            Spacer()
                            Label(record.wakeTime.formatted(date: .omitted, time: .shortened), systemImage: "sun.max")
                        }.font(.caption).foregroundStyle(palette.mutedColor)
                    }
                }
            }
        }.logbookCardRow(palette)
    }
    private func duration(_ minutes: Int) -> String { "\(minutes / 60)h \(minutes % 60)m" }
}

/// Keeps the editable string separate from a saved number. Clearing a formatted
/// field must not reinsert its old value while the next digit is being typed.
struct LogbookNumericField: View {
    let title: String
    @Binding var value: Double
    var integer = false
    var fractionDigits = 2
    @State private var draft: String
    @FocusState private var focused: Bool

    init(_ title: String, value: Binding<Double>, integer: Bool = false, fractionDigits: Int = 2) {
        self.title = title; self._value = value; self.integer = integer; self.fractionDigits = fractionDigits
        _draft = State(initialValue: Self.format(value.wrappedValue, digits: integer ? 0 : fractionDigits))
    }
    var body: some View {
        TextField(title, text: $draft)
            .keyboardType(integer ? .numberPad : .decimalPad)
            .focused($focused)
            .onChange(of: draft) { _, text in
                let normalized = text.replacingOccurrences(of: Locale.current.decimalSeparator ?? ".", with: ".")
                guard let number = text.isEmpty ? 0 : Double(normalized), number.isFinite, number >= 0,
                      !integer || (number.rounded(.down) == number && number < Double(Int.max)) else { return }
                if number != value { value = number }
            }
            .onChange(of: value) { _, number in
                if !focused { draft = Self.format(number, digits: integer ? 0 : fractionDigits) }
            }
            .onChange(of: focused) { _, isFocused in
                if !isFocused { draft = Self.format(value, digits: integer ? 0 : fractionDigits) }
            }
    }
    private static func format(_ number: Double, digits: Int) -> String {
        number == 0 ? "" : number.formatted(.number.grouping(.never).precision(.fractionLength(0...digits)))
    }
}

/// An inline native search field keeps the screen's navigation actions visible
/// while editing, including on systems that relocate managed search to a dock.
struct LogbookSearchControl: View {
    @Binding var text: String
    let placeholder: String
    var onSubmit: () -> Void = {}

    var body: some View {
        HStack(spacing: 4) {
            NativeLogbookSearchBar(text: $text, placeholder: placeholder, submit: onSubmit)
                .frame(height: 48)
            Button {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            } label: {
                Image(systemName: "keyboard.chevron.compact.down").frame(width: 44, height: 44)
            }.buttonStyle(.plain).accessibilityLabel("Hide keyboard").accessibilityIdentifier("keyboard-done")
        }
    }
}

private struct NativeLogbookSearchBar: UIViewRepresentable {
    @Binding var text: String
    let placeholder: String
    let submit: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }
    func makeUIView(context: Context) -> UISearchBar {
        let view = UISearchBar()
        view.searchBarStyle = .minimal
        view.autocapitalizationType = .none
        view.autocorrectionType = .no
        view.placeholder = placeholder
        view.delegate = context.coordinator
        return view
    }
    func updateUIView(_ view: UISearchBar, context: Context) {
        context.coordinator.parent = self
        if view.text != text { view.text = text }
        view.placeholder = placeholder
    }
    final class Coordinator: NSObject, UISearchBarDelegate {
        var parent: NativeLogbookSearchBar
        init(_ parent: NativeLogbookSearchBar) { self.parent = parent }
        func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) { parent.text = searchText }
        func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
            searchBar.resignFirstResponder()
            parent.submit()
        }
    }
}
