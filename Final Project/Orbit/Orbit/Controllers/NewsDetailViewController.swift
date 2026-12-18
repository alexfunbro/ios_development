import UIKit
import SafariServices
import Kingfisher

final class NewsDetailViewController: UIViewController {

    /// Set by the list screen in `prepare(for:sender:)` before this screen appears.
    var article: Article?

    // MARK: - Outlets

    @IBOutlet private weak var heroImageView: UIImageView!
    @IBOutlet private weak var metaLabel: UILabel!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var summaryLabel: UILabel!
    @IBOutlet private weak var readButton: UIButton!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let article else { return }

        metaLabel.text = "\(article.newsSite.uppercased()) · \(article.formattedDate)"
        titleLabel.text = article.title
        summaryLabel.text = article.summary ?? "No summary available."
        readButton.isEnabled = article.articleURL != nil
        heroImageView.kf.setImage(
            with: article.imageURL,
            placeholder: UIImage(systemName: "photo")
        )
    }

    // MARK: - Actions

    @IBAction private func readTapped(_ sender: UIButton) {
        guard let url = article?.articleURL else { return }
        // Opens the full article in an in-app browser, presented modally.
        let safari = SFSafariViewController(url: url)
        present(safari, animated: true)
    }
}
