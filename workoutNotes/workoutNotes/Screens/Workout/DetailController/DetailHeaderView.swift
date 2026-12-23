//
//  Created by Gryaznoy Alexander on 22.11.2026.
//

import UIKit

final class DetailHeaderView: UIView {

    // MARK: - Subviews

    private let dateIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = Constants.Data.dateIconImage
        imageView.tintColor = Constants.Data.dateIconColor

        return imageView
    }()
    
    private let dateLabel: UILabel = {
        let label = UILabel()
        label.textColor = Constants.Data.dateLabelColor
        label.font = Constants.Data.dateLabelFont

        return label
    }()

    private let timeIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = Constants.Data.timeIconImage
        imageView.tintColor = Constants.Data.timeIconColor

        return imageView
    }()

    private let timeLabel: UILabel = {
        let label = UILabel()
        label.textColor = Constants.Data.timeLabelColor

        return label
    }()

    private let exerciseIcon = UIImageView()
    private let exerciseLabel = UILabel()

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(workout: WorkoutModel) {
        let createWorkoutDate = workout.createWorkoutDate.relativeText

        if dateLabel.text != createWorkoutDate {
            dateLabel.text = createWorkoutDate
        }
        dateLabel.text = workout.createWorkoutDate.relativeText

        setupTimer(startWorkout: workout.startWorkoutDate, finishWorkout: workout.endWorkoutDate)

        setNeedsLayout()
    }

    private func setup() {

        clipsToBounds = true

        addSubview(dateIcon)
        addSubview(dateLabel)

        addSubview(timeIcon)
        addSubview(timeLabel)

        addSubview(exerciseIcon)
        addSubview(exerciseLabel)
    }

    private func setupTimer(startWorkout: Date?, finishWorkout: Date?) {
        guard let startWorkout, let finishWorkout else {
            timeIcon.isHidden = true
            timeLabel.isHidden = true
            return
        }

        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute]
        formatter.unitsStyle = .short
        formatter.zeroFormattingBehavior = .dropAll

        timeIcon.isHidden = false

        timeLabel.text = formatter.string(from: startWorkout, to: finishWorkout)
        timeLabel.isHidden = false
    }

    override func layoutSubviews() {

        dateIcon.frame = .init(
            origin: .zero,
            size: Constants.Layout.iconsSize
        )

        let dateLabelSize = dateLabel.sizeThatFits(
            CGSize(
                width: Constants.Layout.dateLabelMaxWidth,
                height: Constants.Layout.iconsSize.height
            )
        )
        dateLabel.frame = .init(
            origin: .init(
                x: dateIcon.frame.maxX + Constants.Layout.dateLabelHorizontalInset,
                y: dateIcon.frame.midY - dateLabelSize.height / 2
            ),
            size: dateLabelSize
        )

        timeIcon.frame = .init(
            origin: .init(
                x: dateLabel.frame.maxX + Constants.Layout.timeIconHorizontalInset,
                y: .zero
            ),
            size: Constants.Layout.iconsSize
        )
        let timeLabelSize = timeLabel.sizeThatFits(
            CGSize(
                width: Constants.Layout.timeLabelMaxWidth,
                height: Constants.Layout.iconsSize.height
            )
        )
        timeLabel.frame = .init(
            origin: .init(
                x: timeIcon.frame.maxX + Constants.Layout.timeLabelHorizontalInset,
                y: timeIcon.frame.midY - timeLabelSize.height / 2
            ),
            size: timeLabelSize
        )
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        return CGSize(
            width: size.width,
            height: Constants.Layout.iconsSize.height
        )
    }
}

private extension DetailHeaderView {

    private struct Constants {
        struct Data {
            static let dateIconImage: UIImage = UIImage(systemName: "calendar")!
            static let dateIconColor: UIColor = .systemGreen

            static let dateLabelColor: UIColor = .white
            static let dateLabelFont: UIFont = .systemFont(ofSize: 18, weight: .medium)

            static let timeIconImage: UIImage = UIImage(systemName: "clock")!
            static let timeIconColor: UIColor = .systemGreen

            static let timeLabelColor: UIColor = .white
        }

        struct Layout {
            static let iconsSize: CGSize = CGSize(width: 25, height: 25)

            static let dateLabelMaxWidth: CGFloat = 60
            static let dateLabelHorizontalInset: CGFloat = 5

            static let timeIconHorizontalInset: CGFloat = 15

            static let timeLabelMaxWidth: CGFloat = 40
            static let timeLabelHorizontalInset: CGFloat = 5
        }
    }
}

private extension Date {
    var relativeText: String {
        let calendar = Calendar.current

        if calendar.isDateInToday(self) {
            return "Today, " + formatted(.dateTime.hour().minute())
        } else if calendar.isDateInYesterday(self) {
            return "Yesterday, " + formatted(.dateTime.hour().minute())
        } else {
            return formatted(.dateTime.month(.abbreviated).day().hour().minute())
        }
    }
}
