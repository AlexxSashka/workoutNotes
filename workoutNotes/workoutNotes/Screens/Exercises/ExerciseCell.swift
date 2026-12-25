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

        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = Constants.Data.titleLabelColor
        label.font = Constants.Data.titleLabelFont
        label.numberOfLines = 1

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

        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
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
        imageView.image = exerciseModel.image
        titleLabel.text = exerciseModel.title
        detailLabel.text = exerciseModel.details

        setNeedsLayout()
    }
}

private extension ExerciseCell {

    private struct Constants {
        struct Data {
            static let imageViewCornerRadious: CGFloat = 10

            static let titleLabelColor: UIColor = .white
            static let titleLabelFont: UIFont = .systemFont(ofSize: 14, weight: .bold)

            static let detailLabelColor: UIColor = .white
            static let detailLabelFont: UIFont = .systemFont(ofSize: 12, weight: .medium)
        }

        struct Layout {
            static let imageViewVerticalInset: CGFloat = 10
            static let imageViewLeftInset: CGFloat = 10
            static let imageViewSize: CGSize = CGSize(width: 60, height: 40)

            static let titleLabelHorizontalInset: CGFloat = 10

            static let detailLabelHorizontalInset: CGFloat = 10
            static let detailLabelTopInset: CGFloat = 7
        }
    }
}
