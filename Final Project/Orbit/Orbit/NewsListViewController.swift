//
//  NewsListViewController.swift
//  Orbit
//

import UIKit
import Kingfisher

final class NewsListViewController: UIViewController {

    private enum Segue {
        static let showDetail = "showDetail"
        static let showFilters = "showFilters"
    }

    /// What the screen is showing right now. Every change redraws the screen in `render()`.
    private enum ScreenState {
        case loading
        case loaded
        case empty
        case failed(String)
    }

    // MARK: - Outlets

    @IBOutlet private weak var categorySegmentedControl: UISegmentedControl!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var messageStackView: UIStackView!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!
    @IBOutlet private weak var filterBarButton: UIBarButtonItem!

    // MARK: - Properties

    private let newsService: NewsServicing = NewsService()
    /// The table always reloads together with its data, so the row count can never get out of sync.
    private var articles: [Article] = [] {
        didSet { tableView.reloadData() }
    }
    private var filter = NewsFilter()
    private var loadTask: Task<Void, Never>?

    private var state: ScreenState = .loading {
        didSet { render() }
    }

    private var selectedCategory: NewsCategory {
        NewsCategory(rawValue: categorySegmentedControl.selectedSegmentIndex) ?? .articles
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        tableView.prefetchDataSource = self
        updateFilterIcon()
        loadArticles()
    }

    // MARK: - Actions

    @IBAction private func categoryChanged(_ sender: UISegmentedControl) {
        loadArticles()
    }

    @IBAction private func retryTapped(_ sender: UIButton) {
        loadArticles()
    }

    // MARK: - Loading

    private func loadArticles() {
        loadTask?.cancel()   // a newer request replaces the old one
        state = .loading

        let category = selectedCategory
        let filter = filter

        // The controller runs on the main actor, so after `await` we are back
        // on the main thread and can update the UI safely.
        loadTask = Task { [weak self] in
            do {
                let result = try await self?.newsService.fetchArticles(category: category, filter: filter) ?? []
                guard let self, !Task.isCancelled else { return }
                articles = filter.apply(to: result)
                state = articles.isEmpty ? .empty : .loaded
            } catch {
                guard let self, !Task.isCancelled else { return }
                state = .failed(error.localizedDescription)
            }
        }
    }

    // MARK: - Rendering

    private func render() {
        switch state {
        case .loading:
            activityIndicator.startAnimating()
            tableView.isHidden = true
            messageStackView.isHidden = true
        case .loaded:
            activityIndicator.stopAnimating()
            tableView.isHidden = false
            messageStackView.isHidden = true
            if !articles.isEmpty {
                tableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: false)
            }
        case .empty:
            showMessage("No news match your filters.", canRetry: false)
        case .failed(let reason):
            showMessage("Couldn't load the news.\n\(reason)", canRetry: true)
        }
    }

    private func showMessage(_ text: String, canRetry: Bool) {
        activityIndicator.stopAnimating()
        tableView.isHidden = true
        messageLabel.text = text
        retryButton.isHidden = !canRetry
        messageStackView.isHidden = false
    }

    private func updateFilterIcon() {
        let iconName = filter.isActive
            ? "line.3.horizontal.decrease.circle.fill"
            : "line.3.horizontal.decrease.circle"
        filterBarButton.image = UIImage(systemName: iconName)
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        switch segue.identifier {
        case Segue.showDetail:
            // Data passed forward: the tapped article goes to the detail screen.
            guard let detail = segue.destination as? NewsDetailViewController,
                  let cell = sender as? UITableViewCell,
                  let indexPath = tableView.indexPath(for: cell) else { return }
            detail.article = articles[indexPath.row]
        case Segue.showFilters:
            // The filters screen will send its result back through the delegate.
            guard let navigation = segue.destination as? UINavigationController,
                  let filters = navigation.topViewController as? FiltersViewController else { return }
            filters.delegate = self
            filters.initialFilter = filter
        default:
            break
        }
    }
}

// MARK: - UITableViewDataSource

extension NewsListViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        articles.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: NewsCell.reuseIdentifier,
            for: indexPath
        ) as! NewsCell
        cell.configure(with: articles[indexPath.row])
        return cell
    }
}

// MARK: - UITableViewDataSourcePrefetching

extension NewsListViewController: UITableViewDataSourcePrefetching {

    /// The table tells us which rows will appear soon, so their images start downloading early.
    func tableView(_ tableView: UITableView, prefetchRowsAt indexPaths: [IndexPath]) {
        let urls = indexPaths
            .filter { $0.row < articles.count }
            .compactMap { articles[$0.row].imageURL }
        ImagePrefetcher(urls: urls).start()
    }
}

// MARK: - UITableViewDelegate

extension NewsListViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

// MARK: - FiltersViewControllerDelegate

extension NewsListViewController: FiltersViewControllerDelegate {

    func filtersViewController(_ controller: FiltersViewController, didApply filter: NewsFilter) {
        // Data passed back from the filters screen.
        self.filter = filter
        updateFilterIcon()
        loadArticles()
    }
}
