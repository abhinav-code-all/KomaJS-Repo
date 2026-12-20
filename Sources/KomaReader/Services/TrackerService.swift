import Foundation
import Observation

/// Free, zero-paywall tracker integration for both AniList and MyAnimeList (MAL API v2).
@MainActor
@Observable
public final class TrackerService {
    public static let shared = TrackerService()

    public var aniListToken: String {
        didSet { UserDefaults.standard.set(aniListToken, forKey: "koma.anilist.token") }
    }

    public var malAccessToken: String {
        didSet { UserDefaults.standard.set(malAccessToken, forKey: "koma.mal.token") }
    }

    public var malClientId: String {
        didSet { UserDefaults.standard.set(malClientId, forKey: "koma.mal.clientId") }
    }

    private let aniListEndpoint = URL(string: "https://graphql.anilist.co")!
    private let malAPIBase = "https://api.myanimelist.net/v2"

    private init() {
        self.aniListToken = UserDefaults.standard.string(forKey: "koma.anilist.token") ?? ""
        self.malAccessToken = UserDefaults.standard.string(forKey: "koma.mal.token") ?? ""
        self.malClientId = UserDefaults.standard.string(forKey: "koma.mal.clientId") ?? ""
    }

    // MARK: - AniList

    public struct AniListMedia: Identifiable, Decodable {
        public let id: Int
        public let title: Title
        public let chapters: Int?

        public struct Title: Decodable {
            public let romaji: String?
            public let english: String?
        }

        public var displayTitle: String {
            title.english ?? title.romaji ?? "Unknown"
        }
    }

    public func searchAniList(title: String) async throws -> [AniListMedia] {
        let query = """
        query ($search: String) {
          Page(page: 1, perPage: 10) {
            media(search: $search, type: MANGA) {
              id
              title { romaji english }
              chapters
            }
          }
        }
        """
        let payload: [String: Any] = ["query": query, "variables": ["search": title]]
        let data = try await postAniList(payload)

        struct Response: Decodable {
            struct DataField: Decodable {
                struct PageField: Decodable {
                    let media: [AniListMedia]
                }
                let Page: PageField
            }
            let data: DataField
        }
        return try JSONDecoder().decode(Response.self, from: data).data.Page.media
    }

    public func updateAniListProgress(mediaId: Int, chapterNumber: Int) async throws {
        guard !aniListToken.isEmpty else { return }
        let mutation = """
        mutation ($mediaId: Int, $progress: Int) {
          SaveMediaListEntry(mediaId: $mediaId, progress: $progress, status: CURRENT) {
            id
            progress
          }
        }
        """
        let payload: [String: Any] = [
            "query": mutation,
            "variables": ["mediaId": mediaId, "progress": chapterNumber]
        ]
        _ = try await postAniList(payload)
    }

    private func postAniList(_ body: [String: Any]) async throws -> Data {
        var req = URLRequest(url: aniListEndpoint)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        if !aniListToken.isEmpty {
            req.setValue("Bearer \(aniListToken)", forHTTPHeaderField: "Authorization")
        }
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, _) = try await URLSession.shared.data(for: req)
        return data
    }

    // MARK: - MyAnimeList (API v2)

    public struct MALManga: Identifiable, Decodable {
        public let id: Int
        public let title: String
        public let numChapters: Int?

        enum CodingKeys: String, CodingKey {
            case id, title
            case numChapters = "num_chapters"
        }
    }

    public func searchMAL(title: String) async throws -> [MALManga] {
        guard let encoded = title.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(malAPIBase)/manga?q=\(encoded)&limit=10&fields=num_chapters") else {
            return []
        }
        var req = URLRequest(url: url)
        if !malAccessToken.isEmpty {
            req.setValue("Bearer \(malAccessToken)", forHTTPHeaderField: "Authorization")
        } else if !malClientId.isEmpty {
            req.setValue(malClientId, forHTTPHeaderField: "X-MAL-CLIENT-ID")
        }
        let (data, _) = try await URLSession.shared.data(for: req)
        struct Wrapper: Decodable {
            struct NodeItem: Decodable {
                let node: MALManga
            }
            let data: [NodeItem]
        }
        return try JSONDecoder().decode(Wrapper.self, from: data).data.map(\.node)
    }

    public func updateMALProgress(mangaId: Int, chapterNumber: Int, status: String = "reading") async throws {
        guard !malAccessToken.isEmpty,
              let url = URL(string: "\(malAPIBase)/manga/\(mangaId)/my_list_status") else {
            return
        }
        var req = URLRequest(url: url)
        req.httpMethod = "PATCH"
        req.setValue("Bearer \(malAccessToken)", forHTTPHeaderField: "Authorization")
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let body = "status=\(status)&num_chapters_read=\(chapterNumber)"
        req.httpBody = body.data(using: .utf8)
        _ = try await URLSession.shared.data(for: req)
    }
}
