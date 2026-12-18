import Foundation
import Combine

@MainActor
final class FactStore: ObservableObject {
    @Published private(set) var facts: [Fact] = []

    func loadFacts() async {
        if let url = Bundle.main.url(forResource: "facts", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([Fact].self, from: data) {
            facts = decoded
        } else {
            facts = Self.seed
        }
    }

    // small seed so the app runs on first build (replace with facts.json later)
    static let seed: [Fact] = [
        Fact(title: "On July 20, 1969, humans first walked on the Moon.",
             body: "Neil Armstrong and Buzz Aldrin spent about 2.5 hours outside the lunar module Eagle during Apollo 11, while Michael Collins orbited above in Columbia.",
             tags: ["U.S. History", "Space"],
             sourceURL: URL(string: "https://www.nasa.gov/")),
        Fact(title: "The Rosetta Stone unlocked Egyptian hieroglyphs.",
             body: "Discovered in 1799, its three scripts—hieroglyphic, demotic, and Greek—let Champollion crack hieroglyphs in 1822.",
             tags: ["Ancient History", "Egypt"]),
        Fact(title: "Ada Lovelace is often called the first computer programmer.",
             body: "In 1843 she wrote an algorithm for Babbage’s Analytical Engine and imagined general-purpose computing.",
             tags: ["Pop Culture", "Technology"])
    ]
}
