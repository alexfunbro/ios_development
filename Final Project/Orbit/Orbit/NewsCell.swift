//
//  NewsCell.swift
//  Orbit
//

import UIKit
import Kingfisher

/// Custom cell for the news list. A class because UIKit cells must subclass UITableViewCell.
final class NewsCell: UITableViewCell {

    static let reuseIdentifier = "NewsCell"

    // MARK: - Outlets

    @IBOutlet private weak var thumbnailImageView: UIImageView!
    @IBOutlet private weak var siteLabel: UILabel!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var dateLabel: UILabel!

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        thumbnailImageView.layer.cornerRadius = 12
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        // The cell is about to show another article: stop the old download and clear old data,
        // so a wrong image never appears after scrolling.
        thumbnailImageView.kf.cancelDownloadTask()
        thumbnailImageView.image = UIImage(systemName: "photo")
        siteLabel.text = nil
        titleLabel.text = nil
        dateLabel.text = nil
    }

    // MARK: - Configuration

    func configure(with article: Article) {
        siteLabel.text = article.newsSite.uppercased()
        titleLabel.text = article.title
        dateLabel.text = article.formattedDate
        // Kingfisher downloads the image, caches it and puts it into the image view.
        // News photos are large, so we shrink them to the thumbnail size right after download:
        // less memory, faster drawing while scrolling.
        let thumbnailSize = CGSize(width: 84, height: 84)
        thumbnailImageView.kf.indicatorType = .activity
        thumbnailImageView.kf.setImage(
            with: article.imageURL,
            placeholder: UIImage(systemName: "photo"),
            options: [
                .processor(DownsamplingImageProcessor(size: thumbnailSize)),
                .scaleFactor(traitCollection.displayScale),
                .transition(.fade(0.2)),
                .cacheOriginalImage
            ]
        )
    }
}
