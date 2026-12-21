import SwiftUI
import UIKit

// Semantic accents supplement each theme's palette; primary text stays theme-controlled.
enum LogbookArea {
    case training, food, progress, recovery, hydration, weight, supplements
    var section: LogbookSection {
        switch self {
        case .training: .training
        case .food: .food
        case .progress: .progress
        case .recovery: .sleep
        case .hydration: .hydration
        case .weight: .weight
        case .supplements: .supplements
        }
    }
    func accent(_ palette: ThemePalette) -> Color { Color(hex: palette.readable(palette.accented(for: section).accent)) }
    func onAccent(_ palette: ThemePalette) -> Color { Color(hex: onAccentHex(palette)) }
    func onAccentHex(_ palette: ThemePalette) -> String {
        let tinted = palette.accented(for: section)
        return PaletteContrast.foreground(tinted.onAccent, on: [palette.readable(tinted.accent)])
    }
    func accentHex(light: Bool) -> String { section.seed(light: light) }

}

private struct LogbookPageSectionKey: EnvironmentKey { static let defaultValue: LogbookSection? = nil }
extension EnvironmentValues {
    var logbookPageSection: LogbookSection? {
        get { self[LogbookPageSectionKey.self] }
        set { self[LogbookPageSectionKey.self] = newValue }
    }
}

struct LogbookPanel: View {
    @Environment(\.logbookPageSection) private var pageSection
    let palette: ThemePalette
    var radius: CGFloat = 22
    var body: some View {
        let palette = pageSection.map { self.palette.accented(for: $0) } ?? self.palette
        DashboardWidgetMaterial(palette: palette, radius: radius)
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous)
                .stroke(palette.borderColor.opacity(palette.widgetBorderOpacity), lineWidth: 0.75))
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
            Image(systemName: symbol).font(.system(size: 20, weight: .medium))
                .foregroundStyle(area.accent(palette))
                .frame(width: 40, height: 40)
                .background(area.accent(palette).opacity(0.13), in: RoundedRectangle(cornerRadius: 20))
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.system(size: 22, weight: .bold, design: palette.typography.displayDesign))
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

private struct LogbookPageStyle: ViewModifier {
    @EnvironmentObject private var store: LogbookStore
    let area: LogbookArea
    func body(content: Content) -> some View {
        let palette = store.state.home.theme.palette
        content
            .environment(\.logbookPageSection, area.section)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(ThemeBackdrop(theme: store.state.home.theme))
            .foregroundStyle(palette.textColor, palette.mutedColor, palette.mutedColor)
            .tint(area.accent(palette))
            .preferredColorScheme(palette.light ? .light : .dark)
            .toolbar(.visible, for: .navigationBar)
            .toolbarBackground(palette.surfaceColor, for: .navigationBar)
            .toolbarBackground(store.state.home.theme.collection == .performance ? .visible : .hidden, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
            .contentMargins(.top, 8, for: .scrollContent)
            .environment(\.defaultMinListRowHeight, 44)

    }
}

/// Standalone controls need their own neutral protection when a light-card theme
/// intentionally uses dark wallpaper. Card-contained controls retain their material.
private struct WallpaperControlProtection: ViewModifier {
    let palette: ThemePalette
    @ViewBuilder func body(content: Content) -> some View {
        if palette.needsWallpaperControlProtection {
            content.foregroundStyle(palette.textColor).background(LogbookPanel(palette: palette, radius: 100))
        } else { content }
    }
}

extension View {
    func logbookWallpaperControl(_ palette: ThemePalette) -> some View { modifier(WallpaperControlProtection(palette: palette)) }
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
        let total = records.reduce(0) { $0 + $1.durationMinutes }
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Sleep duration", systemImage: "moon.fill").font(.headline)
                Spacer()
                Text(records.isEmpty ? "No record" : duration(total)).font(.title2.bold()).monospacedDigit()
            }
            GeometryReader { geometry in
                Capsule().fill(palette.trackColor)
                Capsule().fill(LogbookArea.recovery.accent(palette))
                    .frame(width: geometry.size.width * min(1, Double(total) / Double(max(1, goalMinutes))))
            }.frame(height: 10)
            HStack {
                Text("Goal · \(duration(goalMinutes))")
                Spacer()
                Text("\(records.filter { !$0.isNap }.count) overnight · \(records.filter(\.isNap).count) naps")
            }.font(.caption).foregroundStyle(palette.mutedColor)
        }.logbookCardRow(palette)
        .accessibilityElement(children: .combine)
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
