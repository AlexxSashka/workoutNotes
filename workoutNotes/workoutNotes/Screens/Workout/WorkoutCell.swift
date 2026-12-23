//
//  Created by Gryaznoy Alexander on 11.11.2026.
//
import UIKit

final class WorkoutCell: UICollectionViewCell {

    static let reuseIdentifier = "WorkoutCell"

    // MARK: - Subviews

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = Constants.Data.titleColor
        label.font = Constants.Data.titleFont
        label.textAlignment = .left
        label.lineBreakMode = .byTruncatingTail

        return label
    }()

    private let dateLabel: UILabel = {
        let label = UILabel()
        label.textColor = Constants.Data.dateColor
        label.font = Constants.Data.dateFont
        label.textAlignment = .left

        return label
    }()

    private let separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = Constants.Data.separatorColor

        return view
    }()

    private let exerciseCountImage: UIImageView = {
        let imageView = UIImageView()
        imageView.image = Constants.Data.exerciseCountImage
        imageView.tintColor = Constants.Data.exerciseCountImageColor

        return imageView
    }()

    private let exerciseLabel: UILabel = {
        let label = UILabel()
        label.textColor = Constants.Data.exerciseLabelColor
        label.font = Constants.Data.exerciseLabelFont
        label.textAlignment = .left

        return label
    }()

    private let timerImage: UIImageView = {
        let imageView = UIImageView()
        imageView.image = Constants.Data.timerImage
        imageView.tintColor = Constants.Data.timerImageColor

        return imageView
    }()

    private let timerLabel: UILabel = {
        let label = UILabel()
        label.textColor = Constants.Data.timerLabelColor
        label.font = Constants.Data.timerLabelFont
        label.textAlignment = .left

        return label
    }()

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)

        setupCellView()
        addSubviews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setups

    private func setupCellView() {
        contentView.backgroundColor = Constants.Data.cellColor
        contentView.layer.cornerRadius = Constants.Data.cellCornerRadius

        contentView.clipsToBounds = true
    }

    private func addSubviews() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(dateLabel)
        contentView.addSubview(separatorView)
        contentView.addSubview(exerciseCountImage)
        contentView.addSubview(exerciseLabel)
        contentView.addSubview(timerImage)
        contentView.addSubview(timerLabel)
    }

    // MARK: - Configure

    public func configure(
        workoutModel: WorkoutModel
    ) {
        prepareCellForReuse()

        titleLabel.text = workoutModel.workoutTitle
        dateLabel.text = workoutModel.createWorkoutDate.formatted(date: .abbreviated, time: .shortened)

        if workoutModel.exercises.count >= 0 { // надо потом убрать равно
            exerciseLabel.text = "\(workoutModel.exercises.count) Exercises"
        } else {
            exerciseCountImage.isHidden = true
            exerciseLabel.isHidden = true
        }

        if let workoutDuration = workoutDuration(
            startWorkout: workoutModel.startWorkoutDate,
            finishWorkout: workoutModel.endWorkoutDate
        ) {
            timerLabel.text = workoutDuration
        } else {
            timerImage.isHidden = true
            timerLabel.isHidden = true
        }

        if exerciseLabel.isHidden || timerLabel.isHidden {
            separatorView.isHidden = true
        }

        setNeedsLayout()
    }

    private func workoutDuration(
        startWorkout: Date?,
        finishWorkout: Date?
    ) -> String? { // надо положить на нужное место
        guard let startWorkout, let finishWorkout else {
            return nil
        }

        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute]
        formatter.unitsStyle = .short
        formatter.zeroFormattingBehavior = .dropAll

        return formatter.string(from: startWorkout, to: finishWorkout)
    }

    private func prepareCellForReuse() {
        separatorView.isHidden = false
        exerciseCountImage.isHidden = false
        exerciseLabel.isHidden = false
        timerImage.isHidden = false
        timerLabel.isHidden = false
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        let availableWidth = contentView.bounds.width - Constants.Layout.horizontalInset * 2

        let titleLabelSize = titleLabel.sizeThatFits(
            CGSize(
                width: availableWidth,
                height: .greatestFiniteMagnitude
            )
        )
        titleLabel.frame = .init(
            origin: .init(
                x: Constants.Layout.horizontalInset,
                y: Constants.Layout.verticalInset
            ),
            size: titleLabelSize
        )

        let dateLabelSize = dateLabel.sizeThatFits(
            CGSize(
                width: availableWidth,
                height: .greatestFiniteMagnitude
            )
        )
        dateLabel.frame = .init(
            origin: .init(
                x: Constants.Layout.horizontalInset,
                y: titleLabel.frame.maxY + Constants.Layout.dateLabelInset
            ),
            size: dateLabelSize
        )

        separatorView.frame = .init(
            origin: .init(
                x: Constants.Layout.horizontalInset,
                y: dateLabel.frame.maxY + Constants.Layout.separatorInset
            ),
            size: .init(
                width: availableWidth,
                height: Constants.Layout.separatorHeight
            )
        )

        exerciseCountImage.frame = .init(
            origin: .init(
                x: Constants.Layout.horizontalInset,
                y: separatorView.frame.maxY + Constants.Layout.footerVerticalInset
            ),
            size: Constants.Layout.exerciseCountImageSize
        )

        let exerciseLabelSize = exerciseLabel.sizeThatFits(
            CGSize(
                width: availableWidth / 2,
                height: .greatestFiniteMagnitude
            )
        )
        exerciseLabel.frame = .init(
            origin: .init(
                x: exerciseCountImage.frame.maxX + Constants.Layout.exerciseLabelHorizontalInset,
                y: exerciseCountImage.frame.midY - exerciseLabelSize.height / 2
            ),
            size: exerciseLabelSize
        )

        timerImage.frame = .init(
            origin: .init(
                x: exerciseLabel.frame.maxX + Constants.Layout.timerImageInset,
                y: exerciseCountImage.frame.origin.y
            ),
            size: Constants.Layout.timerImageSize
        )

        let timerLabelSize = timerLabel.sizeThatFits(
            CGSize(
                width: availableWidth / 2,
                height: .greatestFiniteMagnitude
            )
        )
        timerLabel.frame = .init(
            origin: .init(
                x: timerImage.frame.maxX + Constants.Layout.timerLabelInset,
                y: timerImage.frame.midY - timerLabelSize.height / 2
            ),
            size: timerLabelSize
        )
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let availableWidth = size.width - Constants.Layout.horizontalInset * 2

        let titleLabelSize = titleLabel.sizeThatFits(
            CGSize(
                width: availableWidth,
                height: .greatestFiniteMagnitude
            )
        )
        let titleLabelMaxY = Constants.Layout.verticalInset + titleLabelSize.height

        let dateLabelSize = dateLabel.sizeThatFits(
            CGSize(
                width: availableWidth,
                height: .greatestFiniteMagnitude
            )
        )
        let dateLabelMaxY = titleLabelMaxY + Constants.Layout.dateLabelInset + dateLabelSize.height

        if separatorView.isHidden {
            return CGSize(
                width: size.width,
                height: dateLabelMaxY + Constants.Layout.bottomInset
            )
        }

        let separatorMaxY = dateLabelMaxY + Constants.Layout.separatorInset + Constants.Layout.separatorHeight

        let footerMaxY = separatorMaxY + Constants.Layout.footerVerticalInset + Constants.Layout.exerciseCountImageSize.height

        return CGSize(
            width: size.width,
            height: footerMaxY + Constants.Layout.bottomInset
        )
    }
}

private extension WorkoutCell {

    private struct Constants {

        struct Layout {
            static let verticalInset: CGFloat = 7
            static let horizontalInset: CGFloat = 15

            static let dateLabelInset: CGFloat = 4

            static let separatorInset: CGFloat = 3
            static let separatorHeight: CGFloat = 0.5

            static let footerVerticalInset: CGFloat = 10

            static let exerciseCountImageSize: CGSize = CGSize(width: 24, height: 24)

            static let exerciseLabelHorizontalInset: CGFloat = 5

            static let timerImageSize: CGSize = CGSize(width: 24, height: 24)
            static let timerImageInset: CGFloat = 20

            static let timerLabelInset: CGFloat = 5

            static let bottomInset: CGFloat = 7
        }

        struct Data {
            static let titleColor: UIColor = .white
            static let titleFont: UIFont = .systemFont(ofSize: 22, weight: .semibold)

            static let dateColor: UIColor = .white
            static let dateFont: UIFont = .systemFont(ofSize: 14, weight: .light)

            static let separatorColor: UIColor = .white

            static let exerciseCountImage: UIImage = UIImage(systemName: "list.bullet.clipboard")!
            static let exerciseCountImageColor: UIColor = .white

            static let exerciseLabelColor: UIColor = .white
            static let exerciseLabelFont: UIFont = .systemFont(ofSize: 12, weight: .medium)

            static let timerImage: UIImage = UIImage(systemName: "stopwatch")!
            static let timerImageColor: UIColor = .white

            static let timerLabelColor: UIColor = .white
            static let timerLabelFont: UIFont = .systemFont(ofSize: 12, weight: .medium)

            static let cellColor: UIColor = UIColor(
                red: 0 / 255,
                green: 131 / 255,
                blue: 110 / 255,
                alpha: 1.0
            )
            static let cellCornerRadius: CGFloat = 20
        }
    }
}
