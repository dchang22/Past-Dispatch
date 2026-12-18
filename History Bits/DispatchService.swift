import Foundation

/// Downloads each day's **Dispatch** from the Past Dispatch database (Supabase).
///
/// Briefs are written, reviewed and scheduled in the Control Center (ControlCenter/ in the repo).
/// The publishable key below is meant to ship inside the app: the database's security rules
/// only let it read briefs whose Dispatch has already been released.
enum DispatchService {
    // Fill these in from Supabase: Project Settings → API Keys (and the project URL).
    // While they are empty, the app builds each Dispatch from the bundled facts.json.
    static let projectURL = ""          // e.g. "https://abcdefghijkl.supabase.co"
    static let publishableKey = ""      // starts with "sb_publishable_"

    static var isConfigured: Bool { !projectURL.isEmpty && !publishableKey.isEmpty }

    private struct Row: Decodable {
        let id: UUID
        let headline: String
        let body: String
        let tags: [String]?
        let source_url: String?
    }

    /// The briefs scheduled for `day` ("yyyy-MM-dd"), in reading order.
    /// Returns nil if the app isn't connected yet, the network fails, or nothing is scheduled.
    static func fetchDispatch(for day: String) async -> [Fact]? {
        guard isConfigured, var components = URLComponents(string: projectURL + "/rest/v1/briefs") else { return nil }
        components.queryItems = [
            URLQueryItem(name: "select", value: "id,headline,body,tags,source_url"),
            URLQueryItem(name: "status", value: "eq.scheduled"),
            URLQueryItem(name: "publish_date", value: "eq.\(day)"),
            URLQueryItem(name: "order", value: "position.asc"),
        ]
        guard let url = components.url else { return nil }

        var request = URLRequest(url: url, timeoutInterval: 10)
        request.setValue(publishableKey, forHTTPHeaderField: "apikey")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
            let rows = try JSONDecoder().decode([Row].self, from: data)
            let briefs = rows.map {
                Fact(id: $0.id, title: $0.headline, body: $0.body, tags: $0.tags,
                     sourceURL: $0.source_url.flatMap(URL.init(string:)))
            }
            return briefs.isEmpty ? nil : briefs
        } catch {
            print("⚠️ Couldn't download today's Dispatch: \(error.localizedDescription)")
            return nil
        }
    }
}
