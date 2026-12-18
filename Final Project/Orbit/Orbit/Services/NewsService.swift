import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case badStatus(Int)
    case decoding

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request address is invalid."
        case .badStatus(let code):
            return "The server answered with status \(code)."
        case .decoding:
            return "The server sent data in an unexpected format."
        }
    }
}

/// The list screen depends on this protocol, not on the concrete class,
/// so the service could be swapped (for example, for a fake one in tests).
protocol NewsServicing {
    func fetchArticles(category: NewsCategory, filter: NewsFilter) async throws -> [Article]
}

/// All networking lives here, outside the view controllers.
final class NewsService: NewsServicing {

    private let baseURL = "https://api.spaceflightnewsapi.net/v4/"
    private let session: URLSession
    private let decoder = JSONDecoder()

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchArticles(category: NewsCategory, filter: NewsFilter) async throws -> [Article] {
        var components = URLComponents(string: baseURL + category.path + "/")
        var queryItems = [
            URLQueryItem(name: "limit", value: "30"),
            URLQueryItem(name: "ordering", value: filter.sortOrder.apiValue)
        ]
        // A few archive entries have no real date and come back as 1 Jan 1970.
        // Asking only for news published after 2000 keeps the real oldest articles but drops those.
        if filter.sortOrder == .oldestFirst {
            queryItems.append(URLQueryItem(name: "published_at_gte", value: "2000-01-01T00:00:00Z"))
        }
        let search = filter.searchText.trimmingCharacters(in: .whitespaces)
        if !search.isEmpty {
            queryItems.append(URLQueryItem(name: "search", value: search))
        }
        components?.queryItems = queryItems

        guard let url = components?.url else {
            throw NetworkError.invalidURL
        }

        // `await` suspends here without blocking the main thread.
        let (data, response) = try await session.data(from: url)

        if let httpResponse = response as? HTTPURLResponse,
           !(200..<300).contains(httpResponse.statusCode) {
            throw NetworkError.badStatus(httpResponse.statusCode)
        }

        do {
            return try decoder.decode(ArticleListResponse.self, from: data).results
        } catch {
            throw NetworkError.decoding
        }
    }
}
