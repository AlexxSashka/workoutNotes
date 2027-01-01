//
//  Created by Gryaznoy Alexander on 25.12.2026.
//

import UIKit

final class ExerciseCell: UICollectionViewCell {

    static let reuseIdentifier = "ExerciseCell"

    // MARK: - Subviews

    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = Constants.Data.imageViewCornerRadious
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFill
        imageView.backgroundColor = Constants.Colors.imageViewPlaceholderColor

        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = Constants.Data.titleLabelColor
        label.font = Constants.Data.titleLabelFont
        label.numberOfLines = 2

        return label
    }()

    private let detailLabel: UILabel = {
        let label = UILabel()
        label.textColor = Constants.Data.detailLabelColor
        label.font = Constants.Data.detailLabelFont
        label.numberOfLines = 3

        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)

        setupCellView()
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupCellView() {
        contentView.backgroundColor = Constants.Colors.cellColor
        contentView.layer.cornerRadius = 20

        contentView.clipsToBounds = true
    }

    private func setup() {
        contentView.addSubview(imageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(detailLabel)
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        imageView.frame = .init(
            origin: .init(
                x: Constants.Layout.imageViewLeftInset,
                y: Constants.Layout.imageViewVerticalInset
            ),
            size: Constants.Layout.imageViewSize
        )

        let textAvailableWidth = contentView.bounds.width - imageView.frame.maxX - Constants.Layout.titleLabelHorizontalInset * 2

        let titleSize = titleLabel.sizeThatFits(
            CGSize(
                width: textAvailableWidth,
                height: .greatestFiniteMagnitude
            )
        )
        titleLabel.frame = .init(
            origin: .init(
                x: imageView.frame.maxX + Constants.Layout.titleLabelHorizontalInset,
                y: imageView.frame.minY
            ),
            size: titleSize
        )

        let detailLabelSize = detailLabel.sizeThatFits(
            CGSize(
                width: textAvailableWidth,
                height: .greatestFiniteMagnitude
            )
        )
        detailLabel.frame = .init(
            origin: .init(
                x: imageView.frame.maxX + Constants.Layout.detailLabelHorizontalInset,
                y: titleLabel.frame.maxY + Constants.Layout.detailLabelTopInset
            ),
            size: detailLabelSize
        )
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        return CGSize(
            width: size.width,
            height: Constants.Layout.imageViewVerticalInset * 2 + Constants.Layout.imageViewSize.height
        )
    }

    public func configure(
        exerciseModel: ExerciseModel
    ) {
        if let image = exerciseModel.image {
            imageView.image = image
            imageView.contentMode = .scaleAspectFill
            imageView.tintColor = nil
        } else {
            imageView.image = Constants.Data.imageViewPlaceholderImage
            imageView.contentMode = .center
            imageView.tintColor = Constants.Colors.imageViewPlaceholderTintColor
        }

        titleLabel.text = exerciseModel.title
        detailLabel.text = exerciseModel.details

        setNeedsLayout()
    }
}

private extension ExerciseCell {

    private struct Constants {
        struct Data {
            static let imageViewCornerRadious: CGFloat = 20
            static let imageViewPlaceholderImage: UIImage = UIImage(
                systemName: "figure.strengthtraining.traditional",
                withConfiguration: UIImage.SymbolConfiguration(pointSize: 50, weight: .regular)
            )!

            static let titleLabelColor: UIColor = .white
            static let titleLabelFont: UIFont = .systemFont(ofSize: 18, weight: .semibold)

            static let detailLabelColor: UIColor = .white
            static let detailLabelFont: UIFont = .systemFont(ofSize: 12, weight: .medium)
        }

        struct Layout {
            static let imageViewVerticalInset: CGFloat = 10
            static let imageViewLeftInset: CGFloat = 10
            static let imageViewSize: CGSize = CGSize(width: 120, height: 80)

            static let titleLabelHorizontalInset: CGFloat = 10

            static let detailLabelHorizontalInset: CGFloat = 10
            static let detailLabelTopInset: CGFloat = 7
        }

        struct Colors {
            static let cellColor: UIColor = UIColor(
                red: 64 / 255,
                green: 156 / 255,
                blue: 141 / 255,
                alpha: 1.0
            )

            static let imageViewPlaceholderColor: UIColor = .black.withAlphaComponent(0.15)
            static let imageViewPlaceholderTintColor: UIColor = .white.withAlphaComponent(0.7)
        }
    }
}
