import Foundation

struct Fact: Identifiable, Codable, Hashable {
    let id: UUID
    let title: String          // one-sentence fun fact
    let body: String           // 4–6 sentence paragraph
    let tags: [String]?        // categories shown as a chip
    let sourceURL: URL?

    init(id: UUID = UUID(), title: String, body: String, tags: [String]? = nil, sourceURL: URL? = nil) {
        self.id = id
        self.title = title
        self.body = body
        self.tags = tags
        self.sourceURL = sourceURL
    }

    // Custom Decodable: accept UUID, string UUID, or no id at all
    enum CodingKeys: String, CodingKey { case id, title, body, tags, sourceURL }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        // id can be UUID, UUID-as-string, or absent
        if let uuid = try? c.decode(UUID.self, forKey: .id) {
            self.id = uuid
        } else if let idString = try? c.decode(String.self, forKey: .id),
                  let uuid = UUID(uuidString: idString) {
            self.id = uuid
        } else {
            self.id = UUID()
        }

        self.title = try c.decode(String.self, forKey: .title)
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
}
