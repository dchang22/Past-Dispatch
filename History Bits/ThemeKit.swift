import SwiftUI
import Combine

// MARK: - Usage
// ThemeManager is injected once in RootView with .environmentObject(theme).
// Screens paint their background with ThemedBackground() and take colors from theme.current.
// Each theme decides whether it is dark (so system text turns light) and whether it shows stars.

public final class ThemeManager: ObservableObject {
    public static let shared = ThemeManager()

    @AppStorage("hb.themeStyle") public var styleRaw: Int = ThemeStyle.arabianNights.rawValue {
        didSet { objectWillChange.send() }
    }

    // Kept only to carry over the old "Night Mode" switch (see init).
    @AppStorage("hb.nightModeOn") private var legacyNightModeOn: Bool = false
    @AppStorage("hb.themeMigrated.v2") private var migratedV2: Bool = false

    init() {
        // The old "Modern Academic + Night Mode" combination is now the Arabian Nights theme.
        if !migratedV2 {
            if legacyNightModeOn && styleRaw == ThemeStyle.academicBlue.rawValue {
                styleRaw = ThemeStyle.arabianNights.rawValue
            }
            legacyNightModeOn = false
            migratedV2 = true
        }
    }

    public var style: ThemeStyle {
        get { ThemeStyle(rawValue: styleRaw) ?? .arabianNights }
        set { styleRaw = newValue.rawValue }
    }

    public var current: ThemePalette { style.palette }
}

public enum ThemeStyle: Int, CaseIterable, Identifiable {
    // Raw values are stored on the device; 0 and 1 were the old Warm Vintage and Modern Academic.
    case versailles = 0
    case academicBlue = 1
    case arabianNights = 2

    public var id: Int { rawValue }

    /// Order shown in pickers.
    public static var allCases: [ThemeStyle] { [.arabianNights, .academicBlue, .versailles] }

    public var title: String {
        switch self {
        case .arabianNights: return "Arabian Nights"
        case .academicBlue:  return "Academic Blue"
        case .versailles:    return "Versailles"
        }
    }

    public var subtitle: String {
        switch self {
        case .arabianNights: return "Midnight indigo, gold, and starlight"
        case .academicBlue:  return "Navy and scholar's gold"
        case .versailles:    return "Ivory, royal blue, and gilding"
        }
    }

    public var palette: ThemePalette {
        switch self {
        case .arabianNights: return .arabianNights
        case .academicBlue:  return .academicBlue
        case .versailles:    return .versailles
        }
    }
}

public struct ThemePalette {
    public var background: Color
    public var card: Color
    public var textPrimary: Color
    public var textSecondary: Color
    public var accent: Color         // links, buttons, highlights
    public var onAccent: Color       // text drawn on top of `accent`
    public var separator: Color
    public var shadowOpacity: Double
    public var statAccent: Color     // counters and small highlights
    public var isDark: Bool          // dark themes make system text and controls light
    public var showsStars: Bool
    public var starColor: Color

    public var colorScheme: ColorScheme { isDark ? .dark : .light }

    // MARK: Arabian Nights — midnight indigo, cream text, gold, starlight
    public static let arabianNights = ThemePalette(
        background:    Color(hex: "#0B1026"),
        card:          Color(hex: "#161C3D"),
        textPrimary:   Color(hex: "#F3E9D2"),
        textSecondary: Color(hex: "#F3E9D2").opacity(0.70),
        accent:        Color(hex: "#E3B04B"),
        onAccent:      Color(hex: "#1A1405"),
        separator:     Color.white.opacity(0.12),
        shadowOpacity: 0.35,
        statAccent:    Color(hex: "#E3B04B"),
        isDark:        true,
        showsStars:    true,
        starColor:     Color(hex: "#F6E7B8")
    )

    // MARK: Academic Blue — navy and scholar's gold
    public static let academicBlue = ThemePalette(
        background:    Color(hex: "#0A2540"),
        card:          Color(hex: "#0F2E57"),
        textPrimary:   Color(hex: "#F4F6F8"),
        textSecondary: Color.white.opacity(0.78),
        accent:        Color(hex: "#FFD54A"),
        onAccent:      Color(hex: "#0A2540"),
        separator:     Color.white.opacity(0.12),
        shadowOpacity: 0.18,
        statAccent:    Color(hex: "#FFD54A"),
        isDark:        true,
        showsStars:    false,
        starColor:     .clear
    )

    // MARK: Versailles — ivory, royal blue, gilding
    public static let versailles = ThemePalette(
        background:    Color(hex: "#FBF8F1"),
        card:          Color(hex: "#F1EADB"),
        textPrimary:   Color(hex: "#1E1E24"),
        textSecondary: Color(hex: "#1E1E24").opacity(0.62),
        accent:        Color(hex: "#1B2F6B"),
        onAccent:      Color.white,
        separator:     Color.black.opacity(0.10),
        shadowOpacity: 0.12,
        statAccent:    Color(hex: "#B08D2E"),
        isDark:        false,
        showsStars:    false,
        starColor:     .clear
    )
}

// MARK: - Background

/// The full-screen background for a theme: its color, plus stars when the theme has them.
struct ThemedBackground: View {
    @EnvironmentObject var theme: ThemeManager

    var body: some View {
        ZStack {
            theme.current.background
            if theme.current.showsStars {
                StarryBackground(color: theme.current.starColor)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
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

    /// Avoid white nav bars with NavigationStack, and keep the bar's text readable.
    func themedNavBar(_ theme: ThemePalette) -> some View {
        self
            .toolbarBackground(theme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(theme.colorScheme, for: .navigationBar)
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
