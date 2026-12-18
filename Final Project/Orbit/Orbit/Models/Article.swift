import Foundation

/// One news item from the Spaceflight News API (articles, blogs and reports share this shape).
struct Article: Decodable {
    let id: Int
    let title: String
    let url: String
    let imageURLString: String?
    let newsSite: String
    let summary: String?
    let publishedAt: String

    // JSON uses snake_case names, Swift uses camelCase, so we map them here.
    private enum CodingKeys: String, CodingKey {
        case id, title, url, summary
        case imageURLString = "image_url"
        case newsSite = "news_site"
        case publishedAt = "published_at"
    }

    // MARK: - Computed properties

    var imageURL: URL? {
        Article.webURL(from: imageURLString)
    }

    var articleURL: URL? {
        Article.webURL(from: url)
    }

    var formattedDate: String {
        guard let date = Formatters.date(fromISO8601: publishedAt) else { return "" }
        return Formatters.displayDate.string(from: date)
    }

    /// Returns a URL only for real web links, so an empty string from the API becomes nil.
    /// Old links use http, which iOS blocks (App Transport Security), so we upgrade them to https.
    private static func webURL(from string: String?) -> URL? {
        guard let string, var components = URLComponents(string: string),
              let scheme = components.scheme, ["http", "https"].contains(scheme) else {
            return nil
        }
        components.scheme = "https"
        return components.url
    }
}

/// The API wraps the list into { "count": ..., "results": [...] }.
struct ArticleListResponse: Decodable {
    let results: [Article]
}
