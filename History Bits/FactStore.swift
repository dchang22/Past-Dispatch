import Foundation
import Combine

/// The library of briefs that Dispatches are built from.
@MainActor
final class FactStore: ObservableObject {
    @Published private(set) var facts: [Fact] = []

    func loadFacts() async {
        // The brief library lives in facts.json, next to this file in the project.
        if let url = Bundle.main.url(forResource: "facts", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([Fact].self, from: data),
           !decoded.isEmpty {
            print("✅ Loaded \(decoded.count) facts from bundle facts.json")
            facts = decoded
            return
        }

        // Last resort: tiny seed so the app still runs if facts.json is missing or invalid.
        print("⚠️ facts.json not found or invalid; using the 3-fact seed")
        facts = Self.seed
    }

    // Small seed for emergency fallback only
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
             tags: ["History of Science", "Technology"])
        
    ]
}
