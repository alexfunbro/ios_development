import Foundation

/// The three tabs of the segmented control. Raw values match the segment indexes.
enum NewsCategory: Int, CaseIterable {
    case articles
    case blogs
    case reports

    /// Path of the matching API endpoint.
    var path: String {
        switch self {
        case .articles:
            return "articles"
        case .blogs:
            return "blogs"
        case .reports:
            return "reports"
        }
    }
}
