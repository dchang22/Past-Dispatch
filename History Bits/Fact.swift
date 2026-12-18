import Foundation
import CryptoKit

/// A **brief**: one item in a Dispatch (headline + short body). See CLAUDE.md for vocabulary.
struct Fact: Identifiable, Codable, Hashable {
    let id: UUID
    let title: String          // the brief's headline (one sentence)
    let body: String           // 4–6 sentence paragraph
    let tags: [String]?        // categories shown as a chip
    let sourceURL: URL?

    init(id: UUID? = nil, title: String, body: String, tags: [String]? = nil, sourceURL: URL? = nil) {
        self.id = id ?? Fact.stableID(for: title)
        self.title = title
        self.body = body
        self.tags = tags
        self.sourceURL = sourceURL
    }

    // Custom Decodable: accept UUID, string UUID, or no id at all
    enum CodingKeys: String, CodingKey { case id, title, body, tags, sourceURL }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        let title = try c.decode(String.self, forKey: .title)

        // id can be UUID, UUID-as-string, or absent.
        // When absent, derive it from the title so the same fact keeps the same id on every launch
        // (otherwise saved facts and read history are lost whenever the app restarts).
        if let uuid = try? c.decode(UUID.self, forKey: .id) {
            self.id = uuid
        } else if let idString = try? c.decode(String.self, forKey: .id),
                  let uuid = UUID(uuidString: idString) {
            self.id = uuid
        } else {
            self.id = Fact.stableID(for: title)
        }

        self.title = title
        self.body = try c.decode(String.self, forKey: .body)
        self.tags = try? c.decode([String].self, forKey: .tags)

        // sourceURL can be URL or String
        if let url = try? c.decode(URL.self, forKey: .sourceURL) {
            self.sourceURL = url
        } else if let s = try? c.decode(String.self, forKey: .sourceURL) {
            self.sourceURL = URL(string: s)
        } else {
            self.sourceURL = nil
        }
    }

    /// A UUID that is always the same for the same title.
    static func stableID(for title: String) -> UUID {
        let normalized = title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let digest = SHA256.hash(data: Data(normalized.utf8))
        var bytes = Array(digest.prefix(16))
        bytes[6] = (bytes[6] & 0x0F) | 0x50   // version 5 style
        bytes[8] = (bytes[8] & 0x3F) | 0x80   // RFC 4122 variant
        return UUID(uuid: (bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
                           bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]))
    }
}
