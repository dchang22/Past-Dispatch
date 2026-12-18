import Foundation

/// How a rank title combines with the reader's name.
enum RankStyle {
    case prefix   // "Private Joeson"
    case suffix   // "Joeson the Herodotean"
}

struct Rank {
    let title: String
    let style: RankStyle
}

/// The one and only rank ladder. A reader moves up one rank every 10 facts read.
let rankLadder: [Rank] = [
    // Military (prefix)
    Rank(title: "Cadet", style: .prefix),
    Rank(title: "Private", style: .prefix),
    Rank(title: "Corporal", style: .prefix),
    Rank(title: "Lieutenant", style: .prefix),
    Rank(title: "Captain", style: .prefix),

    // Academic / historical (suffix)
    Rank(title: "Archivist", style: .suffix),
    Rank(title: "Chronicler", style: .suffix),
    Rank(title: "Antiquarian", style: .suffix),
    Rank(title: "Curator", style: .suffix),
    Rank(title: "Annalist", style: .suffix),
    Rank(title: "Tacitean", style: .suffix),
    Rank(title: "Plinian", style: .suffix),
    Rank(title: "Strategist", style: .suffix),
    Rank(title: "Historian", style: .suffix),
    Rank(title: "Custodian", style: .suffix),
    Rank(title: "Gibbonian", style: .suffix),
    Rank(title: "Scholar", style: .suffix),
    Rank(title: "Herodotean", style: .suffix),
    Rank(title: "Keeper", style: .suffix),
    Rank(title: "Buff", style: .suffix)
]

/// All rank math in one place: which rank, how many stars, and the display title.
struct RankProgress {
    /// Facts a reader must read to move up one rank.
    static let readsPerRank = 100

    let userName: String
    let fullTitle: String
    let titleOnly: String
    let rankIndex: Int
    let stars: Int
    let totalReads: Int

    init(userName: String, totalReads: Int, ladder: [Rank] = rankLadder) {
        let trimmed = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = trimmed.isEmpty ? "You" : trimmed

        let safeReads = max(0, totalReads)
        let index = min(safeReads / Self.readsPerRank, ladder.count - 1)
        // 1–3 stars show progress through the current rank (each third of the way earns a star).
        let intoRank = safeReads - index * Self.readsPerRank
        let starCount = min(3, intoRank * 3 / Self.readsPerRank + 1)

        let rank = ladder[index]
        let starString = String(repeating: "★", count: starCount)

        switch rank.style {
        case .prefix:
            self.fullTitle = "\(rank.title) \(name) \(starString)"
        case .suffix:
            self.fullTitle = "\(name) the \(rank.title) \(starString)"
        }

        self.titleOnly = rank.title
        self.userName = name
        self.rankIndex = index
        self.stars = starCount
        self.totalReads = safeReads
    }

    var isTopRank: Bool { rankIndex >= rankLadder.count - 1 }

    /// Facts read toward the next rank, and how many that rank needs.
    var progressToNext: (done: Int, needed: Int) {
        if isTopRank { return (Self.readsPerRank, Self.readsPerRank) }
        return (totalReads - rankIndex * Self.readsPerRank, Self.readsPerRank)
    }

    var nextRank: Rank? { isTopRank ? nil : rankLadder[rankIndex + 1] }

    /// Total facts needed to reach the rank at `index`.
    static func readsRequired(forRankAt index: Int) -> Int { index * readsPerRank }

    static func index(ofTitle title: String) -> Int? {
        rankLadder.firstIndex { $0.title == title }
    }
}
