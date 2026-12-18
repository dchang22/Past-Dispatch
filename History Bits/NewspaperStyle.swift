import SwiftUI

// Shared building blocks for the newspaper look:
// thin rules instead of cards, serif headlines, small-caps section labels.

enum Brand {
    static let name = "Past Dispatch"
}

enum Typo {
    static let masthead  = Font.system(size: 40, weight: .black, design: .serif)
    static let leadHead  = Font.system(size: 30, weight: .bold, design: .serif)
    static let headline  = Font.system(size: 22, weight: .bold, design: .serif)
    static let articleHead = Font.system(size: 32, weight: .bold, design: .serif)
    static let dek       = Font.system(size: 17, weight: .regular, design: .serif)
    static let body      = Font.system(size: 19, weight: .regular, design: .serif)
    static let kicker    = Font.system(size: 11, weight: .semibold, design: .default)
    static let meta      = Font.system(size: 12, weight: .regular, design: .default)
}

/// A hairline rule, full width.
struct Rule: View {
    @EnvironmentObject var theme: ThemeManager
    var weight: CGFloat = 0.75
    var opacity: Double = 1

    var body: some View {
        Rectangle()
            .fill(theme.current.textPrimary.opacity(0.85 * opacity))
            .frame(height: weight)
    }
}

/// The classic newspaper double rule: a thick line over a thin one.
struct DoubleRule: View {
    var body: some View {
        VStack(spacing: 2) {
            Rule(weight: 2.5)
            Rule(weight: 0.75)
        }
    }
}

/// Small spaced capitals, e.g. "ANCIENT HISTORY".
struct Kicker: View {
    @EnvironmentObject var theme: ThemeManager
    let text: String
    var color: Color? = nil

    var body: some View {
        Text(text.uppercased())
            .font(Typo.kicker)
            .tracking(1.6)
            .foregroundColor(color ?? theme.current.accent)
    }
}

enum EditionDate {
    /// "THURSDAY, DECEMBER 18, 2026"
    static func long(_ date: Date = Date()) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "EEEE, MMMM d, yyyy"
        return f.string(from: date).uppercased()
    }
}

/// One story on the front page: section label, headline, a few lines of the text.
/// No card or rounded corners; stories are separated by rules.
struct ArticleRow: View {
    @EnvironmentObject var theme: ThemeManager
    let fact: Fact
    var isLead: Bool = false
    var isRead: Bool = false

    private var section: String { fact.tags?.first ?? "History" }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Kicker(text: section)
                Spacer()
                if isRead {
                    Kicker(text: "✓ Read", color: theme.current.textSecondary)
                }
            }

            Text(fact.title)
                .font(isLead ? Typo.leadHead : Typo.headline)
                .foregroundColor(theme.current.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)

            Text(fact.body)
                .font(Typo.dek)
                .lineSpacing(3)
                .foregroundColor(theme.current.textSecondary)
                .lineLimit(isLead ? 5 : 3)
                .multilineTextAlignment(.leading)
        }
        .opacity(isRead ? 0.55 : 1)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, isLead ? 18 : 16)
        .contentShape(Rectangle())
    }
}
