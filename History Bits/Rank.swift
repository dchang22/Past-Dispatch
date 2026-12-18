//import Foundation

enum RankStyle {
    case prefix   // "Private Joeson"
    case suffix   // "Joeson the Herodotean"
}

struct Rank {
    let title: String
    let style: RankStyle
}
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

//  Rank.swift
//  History Bits
//
//  Created by Diego Chang on 12/24/25.
//

