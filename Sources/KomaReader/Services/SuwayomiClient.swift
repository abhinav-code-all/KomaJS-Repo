import Foundation
import Observation

/// Full GraphQL client for Suwayomi-Server (`POST /api/graphql`), enabling KomaReader to run
/// 1,000+ Tachiyomi / Keiyoushi / Yuzono `.apk` extensions from a connected Suwayomi server.
@MainActor
@Observable
public final class SuwayomiClient {
    public static let shared = SuwayomiClient()

    public var serverURL: String {
        didSet { UserDefaults.standard.set(serverURL, forKey: "koma.suwayomi.url") }
    }
    public var username: String {
        didSet { UserDefaults.standard.set(username, forKey: "koma.suwayomi.user") }
    }
    public var password: String {
        didSet { KeychainStore.setSecret(password, forKey: "koma.suwayomi.pass") }
    }

    public var isConnected: Bool = false
    public var serverVersion: String?
    public var sources: [SuwayomiSource] = []
    public var extensions: [SuwayomiExtension] = []

    public nonisolated static let sourcePrefix = "suwayomi::"

    private let session: URLSession

    public struct SuwayomiSource: Identifiable, Hashable, Sendable {
        public let id: String
        public let name: String
        public let lang: String
        public let iconURL: String?
        public let isNsfw: Bool

        public var prefixedId: String { "\(SuwayomiClient.sourcePrefix)\(id)" }
    }

    public struct SuwayomiExtension: Identifiable, Hashable, Sendable {
        public var id: String { pkgName }
        public let pkgName: String
        public let name: String
        public let versionName: String
        public let lang: String
        public let isInstalled: Bool
        public let hasUpdate: Bool
        public let isNsfw: Bool
        public let iconURL: String?
    }

    private init() {
        self.serverURL = UserDefaults.standard.string(forKey: "koma.suwayomi.url") ?? ""
        self.username = UserDefaults.standard.string(forKey: "koma.suwayomi.user") ?? ""
        self.password = KeychainStore.migratedString(forKey: "koma.suwayomi.pass")

        let config = URLSessionConfiguration.default
        config.httpCookieAcceptPolicy = .always
        config.httpShouldSetCookies = true
        config.httpCookieStorage = .shared
        config.timeoutIntervalForRequest = 30
        self.session = URLSession(configuration: config)
    }

    public var isConfigured: Bool {
        !normalizedBaseURL.isEmpty && URL(string: normalizedBaseURL) != nil
    }

    public var normalizedBaseURL: String {
        serverURL.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }

    public func authHeaders() -> [String: String] {
        var headers: [String: String] = ["User-Agent": WebViewSolver.defaultUserAgent]
        if !username.isEmpty {
            let raw = "\(username):\(password)"
            if let encoded = raw.data(using: .utf8)?.base64EncodedString() {
                headers["Authorization"] = "Basic \(encoded)"
            }
        }
        return headers
    }

    public func resolveImageURL(_ path: String?) -> String? {
        guard let path, !path.isEmpty else { return nil }
        if path.hasPrefix("http") { return path }
        let suffix = path.hasPrefix("/") ? path : "/\(path)"
        return normalizedBaseURL + suffix
    }

    // MARK: - Connection & Repos

    public func testConnection() async throws -> String {
        let query = """
        query {
          aboutServer {
            name
            version
            buildType
          }
        }
        """
        let json = try await executeGraphQL(query: query)
        if let data = json["data"] as? [String: Any],
           let about = data["aboutServer"] as? [String: Any] {
            let name = about["name"] as? String ?? "Suwayomi"
            let ver = about["version"] as? String ?? ""
            self.isConnected = true
            self.serverVersion = "\(name) \(ver)".trimmingCharacters(in: .whitespaces)
            return self.serverVersion ?? "Connected"
        }
        throw NSError(domain: "SuwayomiClient", code: 1, userInfo: [NSLocalizedDescriptionKey: "Unexpected response from Suwayomi server."])
    }

    public func addExtensionRepo(url repoURL: String) async throws {
        let query = """
        query {
          settings {
            extensionRepos
          }
        }
        """
        let json = try await executeGraphQL(query: query)
        var repos = ((json["data"] as? [String: Any])?["settings"] as? [String: Any])?["extensionRepos"] as? [String] ?? []
        if !repos.contains(repoURL) {
            repos.append(repoURL)
        }
        let mutation = """
        mutation ($repos: [String!]) {
          setSettings(input: { settings: { extensionRepos: $repos } }) {
            settings {
              extensionRepos
            }
          }
        }
        """
        _ = try await executeGraphQL(query: mutation, variables: ["repos": repos])
        _ = try await fetchExtensions(refresh: true)
    }

    // MARK: - Extensions & Sources

    @discardableResult
    public func fetchExtensions(refresh: Bool = false) async throws -> [SuwayomiExtension] {
        let query: String
        if refresh {
            query = """
            mutation {
              fetchExtensions(input: {}) {
                extensions {
                  pkgName
                  name
                  versionName
                  lang
                  isInstalled
                  hasUpdate
                  isNsfw
                  iconUrl
                }
              }
            }
            """
        } else {
            query = """
            query {
              extensions {
                nodes {
                  pkgName
                  name
                  versionName
                  lang
                  isInstalled
                  hasUpdate
                  isNsfw
                  iconUrl
                }
              }
            }
            """
        }
        let json = try await executeGraphQL(query: query)
        let data = json["data"] as? [String: Any]
        let nodes: [[String: Any]]
        if refresh {
            nodes = (data?["fetchExtensions"] as? [String: Any])?["extensions"] as? [[String: Any]] ?? []
        } else {
            nodes = (data?["extensions"] as? [String: Any])?["nodes"] as? [[String: Any]] ?? []
        }

        let mapped = nodes.compactMap { dict -> SuwayomiExtension? in
            guard let pkg = dict["pkgName"] as? String,
                  let name = dict["name"] as? String else { return nil }
            return SuwayomiExtension(
                pkgName: pkg,
                name: name,
                versionName: dict["versionName"] as? String ?? "1.0",
                lang: dict["lang"] as? String ?? "en",
                isInstalled: dict["isInstalled"] as? Bool ?? false,
                hasUpdate: dict["hasUpdate"] as? Bool ?? false,
                isNsfw: dict["isNsfw"] as? Bool ?? false,
                iconURL: resolveImageURL(dict["iconUrl"] as? String)
            )
        }
        self.extensions = mapped
        return mapped
    }

    public func updateExtension(pkgName: String, install: Bool? = nil, update: Bool? = nil, uninstall: Bool? = nil) async throws {
        let mutation = """
        mutation ($pkgName: String!, $install: Boolean, $update: Boolean, $uninstall: Boolean) {
          updateExtension(input: { id: $pkgName, patch: { install: $install, update: $update, uninstall: $uninstall } }) {
            extension {
              pkgName
              isInstalled
              hasUpdate
            }
          }
        }
        """
        var vars: [String: Any] = ["pkgName": pkgName]
        if let install { vars["install"] = install }
        if let update { vars["update"] = update }
        if let uninstall { vars["uninstall"] = uninstall }
        _ = try await executeGraphQL(query: mutation, variables: vars)
        _ = try await fetchExtensions(refresh: false)
        _ = try await fetchSources()
    }

    @discardableResult
    public func fetchSources() async throws -> [SuwayomiSource] {
        let query = """
        query {
          sources {
            nodes {
              id
              name
              lang
              iconUrl
              isNsfw
            }
          }
        }
        """
        let json = try await executeGraphQL(query: query)
        let nodes = ((json["data"] as? [String: Any])?["sources"] as? [String: Any])?["nodes"] as? [[String: Any]] ?? []
        let mapped = nodes.compactMap { dict -> SuwayomiSource? in
            guard let id = dict["id"] as? String,
                  let name = dict["name"] as? String else { return nil }
            return SuwayomiSource(
                id: id,
                name: name,
                lang: dict["lang"] as? String ?? "en",
                iconURL: resolveImageURL(dict["iconUrl"] as? String),
                isNsfw: dict["isNsfw"] as? Bool ?? false
            )
        }
        self.sources = mapped
        return mapped
    }

    // MARK: - Manga, Chapters & Pages

    public func fetchSourceManga(rawSourceId: String, type: String, page: Int, query searchQuery: String? = nil) async throws -> [Manga] {
        let gql = """
        mutation ($source: LongString!, $type: FetchSourceMangaType!, $page: Int!, $query: String) {
          fetchSourceManga(input: { source: $source, type: $type, page: $page, query: $query }) {
            mangas {
              id
              title
              thumbnailUrl
              author
              status
              description
              genre
            }
          }
        }
        """
        var vars: [String: Any] = [
            "source": rawSourceId,
            "type": type,
            "page": page
        ]
        if let searchQuery, !searchQuery.isEmpty {
            vars["query"] = searchQuery
        }
        let json = try await executeGraphQL(query: gql, variables: vars)
        let mangas = ((json["data"] as? [String: Any])?["fetchSourceManga"] as? [String: Any])?["mangas"] as? [[String: Any]] ?? []
        let fullSourceId = "\(Self.sourcePrefix)\(rawSourceId)"
        return mangas.compactMap { dict in
            guard let idInt = dict["id"] as? Int,
                  let title = dict["title"] as? String else { return nil }
            return Manga(
                id: String(idInt),
                sourceId: fullSourceId,
                title: title,
                coverURL: resolveImageURL(dict["thumbnailUrl"] as? String),
                author: dict["author"] as? String,
                status: dict["status"] as? String,
                summary: dict["description"] as? String,
                genres: dict["genre"] as? [String] ?? []
            )
        }
    }

    public func fetchMangaDetails(rawSourceId: String, mangaId: String) async throws -> Manga {
        guard let intId = Int(mangaId) else {
            throw NSError(domain: "SuwayomiClient", code: 2, userInfo: [NSLocalizedDescriptionKey: "Invalid Suwayomi manga ID"])
        }
        let gql = """
        mutation ($id: Int!) {
          fetchManga(input: { id: $id }) {
            manga {
              id
              title
              thumbnailUrl
              author
              status
              description
              genre
            }
          }
        }
        """
        let json = try await executeGraphQL(query: gql, variables: ["id": intId])
        let m = ((json["data"] as? [String: Any])?["fetchManga"] as? [String: Any])?["manga"] as? [String: Any] ?? [:]
        return Manga(
            id: mangaId,
            sourceId: "\(Self.sourcePrefix)\(rawSourceId)",
            title: m["title"] as? String ?? "Manga",
            coverURL: resolveImageURL(m["thumbnailUrl"] as? String),
            author: m["author"] as? String,
            status: m["status"] as? String,
            summary: m["description"] as? String,
            genres: m["genre"] as? [String] ?? []
        )
    }

    public func fetchChapters(rawSourceId: String, mangaId: String) async throws -> [Chapter] {
        guard let intId = Int(mangaId) else { return [] }
        let gql = """
        mutation ($mangaId: Int!) {
          fetchChapters(input: { mangaId: $mangaId }) {
            chapters {
              id
              name
              chapterNumber
              scanlator
              uploadDate
            }
          }
        }
        """
        let json = try await executeGraphQL(query: gql, variables: ["mangaId": intId])
        let list = ((json["data"] as? [String: Any])?["fetchChapters"] as? [String: Any])?["chapters"] as? [[String: Any]] ?? []
        let fullSourceId = "\(Self.sourcePrefix)\(rawSourceId)"
        return list.compactMap { dict in
            guard let id = dict["id"] as? Int else { return nil }
            return Chapter(
                id: String(id),
                mangaId: mangaId,
                sourceId: fullSourceId,
                title: dict["name"] as? String ?? "Chapter",
                chapterNumber: dict["chapterNumber"] as? Double ?? 0,
                scanlator: dict["scanlator"] as? String,
                uploadedAt: dict["uploadDate"] as? String
            )
        }
    }

    public func fetchChapterPages(chapterId: String) async throws -> [MangaPage] {
        guard let intId = Int(chapterId) else { return [] }
        let gql = """
        mutation ($chapterId: Int!) {
          fetchChapterPages(input: { chapterId: $chapterId }) {
            pages
          }
        }
        """
        let json = try await executeGraphQL(query: gql, variables: ["chapterId": intId])
        let pages = ((json["data"] as? [String: Any])?["fetchChapterPages"] as? [String: Any])?["pages"] as? [String] ?? []
        let headers = authHeaders()
        return pages.enumerated().compactMap { idx, path in
            guard let fullURL = resolveImageURL(path) else { return nil }
            return MangaPage(index: idx, imageURL: fullURL, headers: headers)
        }
    }

    // MARK: - GraphQL Transport

    private func executeGraphQL(query: String, variables: [String: Any]? = nil) async throws -> [String: Any] {
        guard isConfigured, let endpoint = URL(string: "\(normalizedBaseURL)/api/graphql") else {
            throw NSError(domain: "SuwayomiClient", code: 400, userInfo: [NSLocalizedDescriptionKey: "Suwayomi server URL is not configured."])
        }
        guard NetworkSecurity.isSecureRemoteURL(endpoint) else {
            throw NSError(domain: "SuwayomiClient", code: 400, userInfo: [
                NSLocalizedDescriptionKey: "Suwayomi server URL must use HTTPS (HTTP is allowed only for local/LAN servers)."
            ])
        }
        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        for (k, v) in authHeaders() {
            req.setValue(v, forHTTPHeaderField: k)
        }
        var payload: [String: Any] = ["query": query]
        if let variables {
            payload["variables"] = variables
        }
        req.httpBody = try JSONSerialization.data(withJSONObject: payload)

        let (data, response) = try await session.data(for: req)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw NSError(domain: "SuwayomiClient", code: http.statusCode, userInfo: [
                NSLocalizedDescriptionKey: "Suwayomi HTTP \(http.statusCode)"
            ])
        }
        let obj = try await Task.detached(priority: .userInitiated) {
            guard let parsed = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                throw NSError(domain: "SuwayomiClient", code: 500, userInfo: [NSLocalizedDescriptionKey: "Invalid JSON from Suwayomi."])
            }
            return parsed
        }.value
        if let errors = obj["errors"] as? [[String: Any]], let msg = errors.first?["message"] as? String {
            throw NSError(domain: "SuwayomiClient", code: 500, userInfo: [NSLocalizedDescriptionKey: "Suwayomi: \(msg)"])
        }
        return obj
    }
}
