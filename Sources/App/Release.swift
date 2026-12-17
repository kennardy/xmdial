import Foundation

struct Version: Comparable {
    let parts: [Int]
    init?(_ value: String) {
        let fields = value.split(separator:".",omittingEmptySubsequences:false)
        guard fields.count == 3, fields.allSatisfy({ (1...3).contains($0.count) && $0.utf8.allSatisfy { (48...57).contains($0) } }) else { return nil }
        parts = fields.compactMap { Int($0) }
    }
    static func < (lhs: Self, rhs: Self) -> Bool { lhs.parts.lexicographicallyPrecedes(rhs.parts) }
}

enum Release {
    static let repo = "kennardy/xmdial"
    static let home = URL(string:"https://github.com/" + repo)!
    static let version = Bundle.main.object(forInfoDictionaryKey:"CFBundleShortVersionString") as? String ?? "1.0.0"
    struct Entry: Decodable {
        let tag_name: String
        let draft: Bool
        let prerelease: Bool
    }
    static func newer(_ data: Data, current: String) throws -> String? {
        let releases = try JSONDecoder().decode([Entry].self,from:data)
        guard let version = Version(current) else { throw URLError(.cannotParseResponse) }
        return releases.compactMap { item -> (Version,String)? in
            guard !item.draft, !item.prerelease, item.tag_name.first == "v", let number = Version(String(item.tag_name.dropFirst())),
                  number > version else { return nil }
            return (number,item.tag_name)
        }.max(by: { $0.0 < $1.0 })?.1
    }
    // Единственный сетевой запрос приложения. Запускается только кнопкой.
    static func check() async throws -> String? {
        var request = URLRequest(url:URL(string:"https://api.github.com/repos/" + repo + "/releases?per_page=100")!,timeoutInterval:12)
        request.setValue("XMDial",forHTTPHeaderField:"User-Agent")
        request.setValue("application/vnd.github+json",forHTTPHeaderField:"Accept")
        let config = URLSessionConfiguration.ephemeral
        config.httpShouldSetCookies = false
        config.urlCredentialStorage = nil
        let session = URLSession(configuration:config)
        defer { session.finishTasksAndInvalidate() }
        let (data,response) = try await session.data(for:request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        return try newer(data,current:version)
    }
}
