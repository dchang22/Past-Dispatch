import SwiftUI
import Combine

// MARK: - Public API (usage tips)
// Add ThemeManager once (App or RootView) and pass .environmentObject(theme).
// On screens: .preferredColorScheme(theme.nightModeOn ? .dark : .light)
//             .background(theme.current.background.ignoresSafeArea())
//             .tint(theme.current.accent)
// Lists:      .scrollContentBackground(.hidden) + .listRowBackground(theme.current.card)
// Nav bars:   .toolbarBackground(theme.current.background, for: .navigationBar)
//             .toolbarBackground(.visible, for: .navigationBar)

public final class ThemeManager: ObservableObject {
    public static let shared = ThemeManager()

    @AppStorage("hb.themeStyle") public var styleRaw: Int = ThemeStyle.warmVintage.rawValue { didSet { objectWillChange.send() } }
    @AppStorage("hb.nightModeOn") public var nightModeOn: Bool = false { didSet { objectWillChange.send() } }

    public var style: ThemeStyle {
        get { ThemeStyle(rawValue: styleRaw) ?? .warmVintage }
        set { styleRaw = newValue.rawValue }
    }

    public var current: ThemePalette {
        switch style {
        case .warmVintage:
            return nightModeOn ? .warmVintageDark : .warmVintageLight
        case .modernAcademic:
            return nightModeOn ? .modernAcademicDark : .modernAcademicLight
        }
    }
}

public enum ThemeStyle: Int, CaseIterable, Identifiable {
    case warmVintage = 0
    case modernAcademic = 1
    public var id: Int { rawValue }
    public var title: String {
        switch self {
        case .warmVintage: return "Warm Vintage"
        case .modernAcademic: return "Modern Academic"
        }
    }
}

public struct ThemePalette {
    public var background: Color
    public var card: Color
    public var textPrimary: Color
    public var textSecondary: Color
    public var accent: Color
    public var separator: Color
    public var shadowOpacity: Double
    public var statAccent: Color   // NEW: for counters like “reads left”

    // MARK: Warm Vintage — parchment + oxblood
    public static let warmVintageLight = ThemePalette(
        background: Color(hex: "#F2EAD3"),
        card:       Color(hex: "#EAD7BB"),
        textPrimary: Color(hex: "#2B2B2B"),
        textSecondary: Color.black.opacity(0.60),
        accent:     Color(hex: "#8B1E3F"),
        separator:  Color.black.opacity(0.10),
        shadowOpacity: 0.20,
        statAccent: Color(hex: "#CDAF72") // warm gold for “reads left”
    )

    public static let warmVintageDark = ThemePalette(
        background: Color(hex: "#12100E"),
        card:       Color(hex: "#1C1713"),
        textPrimary: Color(hex: "#EDE6D9"),
        textSecondary: Color.white.opacity(0.72),
        accent:     Color(hex: "#E04E5A"),
        separator:  Color.white.opacity(0.12),
        shadowOpacity: 0.35,
        statAccent: Color(hex: "#D8B56A")
    )

    // MARK: Modern Academic — royal/navy + yellow
    // Light/primary variant uses a deep navy background with readable light text.
    public static let modernAcademicLight = ThemePalette(
        background: Color(hex: "#0A2540"),     // royal/navy blue
        card:       Color(hex: "#0F2E57"),     // slightly lighter navy for cards
        textPrimary: Color(hex: "#F4F6F8"),    // near-white
        textSecondary: Color.white.opacity(0.78),
        accent:     Color(hex: "#FFD54A"),     // gold/yellow accents
        separator:  Color.white.opacity(0.12),
        shadowOpacity: 0.18,
        statAccent: Color(hex: "#FFD54A")      // yellow for “reads left”
    )

    public static let modernAcademicDark = ThemePalette(
        background: Color(hex: "#061A30"),     // darker navy
        card:       Color(hex: "#0B223D"),
        textPrimary: Color(hex: "#E7EAF0"),
        textSecondary: Color.white.opacity(0.76),
        accent:     Color(hex: "#FFDF6E"),
        separator:  Color.white.opacity(0.12),
        shadowOpacity: 0.26,
        statAccent: Color(hex: "#FFDF6E")
    )
}

// MARK: - Helpers
public extension View {
    func themedCard(_ theme: ThemePalette) -> some View {
        self
            .padding()
            .background(theme.card)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(theme.shadowOpacity), radius: 12, x: 0, y: 6)
    }

    /// Avoid white nav bars with NavigationStack
    func themedNavBar(_ theme: ThemePalette) -> some View {
        self
            .toolbarBackground(theme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }
}

public extension Color {
    init(hex: String) {
        let r, g, b: CGFloat
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if hexSanitized.hasPrefix("#") { hexSanitized.removeFirst() }
        let scanner = Scanner(string: hexSanitized)
        var hexNumber: UInt64 = 0
        if scanner.scanHexInt64(&hexNumber) {
            r = CGFloat((hexNumber & 0xFF0000) >> 16) / 255
            g = CGFloat((hexNumber & 0x00FF00) >> 8) / 255
            b = CGFloat(hexNumber & 0x0000FF) / 255
            self = Color(red: r, green: g, blue: b)
        } else {
            self = Color.clear
        }
    }
}
