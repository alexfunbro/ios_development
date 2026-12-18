import Foundation

enum SortOrder: Int {
    case newestFirst
    case oldestFirst

    /// Value for the API's `ordering` query parameter.
    var apiValue: String {
        switch self {
        case .newestFirst:
            return "-published_at"
        case .oldestFirst:
            return "published_at"
        }
    }
}

/// Settings chosen on the Filters screen and sent back to the list through the delegate.
struct NewsFilter: Equatable {
    var searchText = ""
    var sortOrder: SortOrder = .newestFirst
    var onlyWithImages = false

    /// True when anything differs from the defaults (used to fill the filter icon).
    var isActive: Bool {
        self != NewsFilter()
    }

    /// Filtering the API can't do for us is done here, on the device.
    func apply(to articles: [Article]) -> [Article] {
        guard onlyWithImages else { return articles }
        return articles.filter { $0.imageURL != nil }
    }
}
