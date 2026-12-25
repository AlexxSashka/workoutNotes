//
//  Created by Gryaznoy Alexander on 20.11.2026.
//

import UIKit
import SwiftData

final class WorkoutDetailController : UIViewController {

    // MARK: - Subviews

    private let editRightButton: UIButton = {
        let button = UIButton()

        button.setImage(Constants.Data.editButtonImage, for: .normal)
        button.tintColor = Constants.Data.editButtonColor

        return button
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = Constants.Data.titleLabelColor
        label.font = Constants.Data.titleLabelFont
        label.textAlignment = .left

        return label
    }()

    private lazy var headerView: DetailHeaderView = {
        let header = DetailHeaderView(frame: .zero)
        header.configure(workout: workout)

        return header
    }()

    private lazy var progressButton: UIButton = {
        let button = UIButton()

        var config = UIButton.Configuration.filled()
        config.baseForegroundColor = Constants.Data.progressButtonFontColor
        config.cornerStyle = .capsule
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = Constants.Data.progressButtonFont

            return outgoing
        }

        button.configuration = config

        return button
    }()

    // MARK: - Properties

    let workout: WorkoutModel
    let modelContext: ModelContext

    // MARK: Init

    init(
        modelContext: ModelContext,
        workout: WorkoutModel
    ) {
        self.workout = workout
        self.modelContext = modelContext
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = Constants.Data.backgroundColor

        setup()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        setupNavBarTitle()
    }

    // MAKR: - Setups

    private func setupNavBarTitle() {
        navigationController?.setNavigationBarHidden(false, animated: true)
        navigationController?.hidesBarsOnSwipe = false
    }

    private func setup() {
        titleLabel.text = workout.workoutTitle

        view.addSubview(headerView)
        view.addSubview(titleLabel)
        view.addSubview(progressButton)

        editRightButton.addTarget(
            self,
            action: #selector(didTapEditButton),
            for: .touchUpInside
        )
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: editRightButton)

        progressButton.addTarget(
            self,
            action: #selector(didTapProgressButton),
            for: .touchUpInside
        )

        setupProgressButton()
    }

    // MARK: - Buttons action

    @objc
    private func didTapEditButton() {
        let alertController = UIAlertController(
            title: L10n.Workout.DetailController.edit,
            message: nil,
            preferredStyle: .alert
        )
        let oldTitle = self.workout.workoutTitle

        alertController.addTextField { textField in
            textField.text = oldTitle
            textField.placeholder = L10n.Workout.DetailController.workoutName
            textField.autocapitalizationType = .sentences
        }

        let saveAction = UIAlertAction(
            title: L10n.Workout.DetailController.save,
            style: .default
        ) { [weak self] _ in
            guard
                let self,
                let newTitle = alertController.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                !newTitle.isEmpty,
                oldTitle != newTitle
            else {
                return
            }

            self.workout.workoutTitle = newTitle
            do {
                try self.modelContext.save()
                titleLabel.text = newTitle
            } catch {
                print("Не получилось изменить название: \(error)")
            }
        }
        let cancelAction = UIAlertAction(
            title: L10n.Workout.DetailController.cancel,
            style: .cancel
        )

        alertController.addAction(saveAction)
        alertController.addAction(cancelAction)

        present(alertController, animated: true)
    }

    @objc
    private func didTapProgressButton() {

        let state = getProgressButtonState()

        switch state {
        case .draft:
            workout.startWorkoutDate = .now
            do {
                try modelContext.save()
            } catch {
                print("Не получилось задать время старта тренировки")
            }
        case .inProgress:
            workout.endWorkoutDate = .now
            do {
                try modelContext.save()
            } catch {
                print("Не получилось задать время окончания тренировки")
            }
        case .done:
            return
        }

        changeProgressButtonState()
    }

    // MARK: - Layout

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        let availableWidth = view.bounds.width - Constants.Layout.horizontalInset * 2

        let titleLabelSize = titleLabel.sizeThatFits(
            CGSize(
                width: availableWidth,
                height: .greatestFiniteMagnitude
            )
        )
        titleLabel.frame = .init(
            origin: .init(
                x: Constants.Layout.horizontalInset,
                y: view.safeAreaInsets.top
            ),
            size: titleLabelSize
        )

        let headerSize = headerView.sizeThatFits(
            CGSize(
                width: availableWidth,
                height: .greatestFiniteMagnitude
            )
        )
        headerView.frame = .init(
            origin: .init(
                x: Constants.Layout.horizontalInset,
                y: titleLabel.frame.maxY + Constants.Layout.headerVerticalInset
            ),
            size: headerSize
        )

        let progressButtonWidth = view.bounds.width / 2
        progressButton.frame = .init(
            origin: .init(
                x: view.bounds.midX - progressButtonWidth / 2,
                y: view.bounds.height - Constants.Layout.progressButtonBottomInset - Constants.Layout.progressButtonHeight
            ),
            size: .init(
                width: progressButtonWidth,
                height: Constants.Layout.progressButtonHeight
            )
        )
    }
}

// MARK: - Progress button

private extension WorkoutDetailController {

    private func getProgressButtonState() -> ProgressButtonState {
        if workout.startWorkoutDate == nil {
            return .draft
        } else {
            if workout.endWorkoutDate == nil {
                return .inProgress
            } else {
                return .done
            }
        }
    }

    private func setupProgressButton() {
        let state = getProgressButtonState()

        switch state {
        case .draft:
            progressButton.isHidden = false
            progressButton.configuration?.baseBackgroundColor = Constants.Data.progressButtonStartColor
            progressButton.configuration?.title = L10n.Workout.DetailController.startWorkout
        case .inProgress:
            progressButton.isHidden = false
            progressButton.configuration?.baseBackgroundColor = Constants.Data.progressButtonFinishColor
            progressButton.configuration?.title = L10n.Workout.DetailController.finishWorkout
        case .done:
            headerView.configure(workout: workout)
            progressButton.isHidden = true
        }
    }

    private func changeProgressButtonState() {

        UIView.animate(
            withDuration: Constants.Data.hideProgressButtonTime,
            animations: {
                progressButton.center.y += progressButton.frame.height + Constants.Layout.progressButtonBottomInset
            }
        ) { [weak self] _ in
            self?.setupProgressButton()

            UIView.animate(
                withDuration: Constants.Data.showProgressButtonTime,
                animations: {
                    guard let self else {
                        return
                    }
                    self.progressButton.center.y = self.view.bounds.height - Constants.Layout.progressButtonBottomInset - Constants.Layout.progressButtonHeight / 2
                }
            )
        }
    }
}

// MARK: - Constants

private extension WorkoutDetailController {

    enum ProgressButtonState {
        case draft
        case inProgress
        case done
    }

    private struct Constants {
        struct Data {
            static let backgroundColor: UIColor = .secondarySystemBackground

            static let editButtonImage: UIImage = UIImage(
                systemName: "pencil",
                withConfiguration: UIImage.SymbolConfiguration(pointSize: 20, weight: .bold)
            )!
            static let editButtonColor: UIColor = .white

            static let titleLabelColor: UIColor = .white
            static let titleLabelFont: UIFont = .systemFont(ofSize: 35, weight: .bold)

            static let hideProgressButtonTime: TimeInterval = 0.25
            static let showProgressButtonTime: TimeInterval = 0.25

            static let progressButtonFont: UIFont = .systemFont(ofSize: 25, weight: .semibold)
            static let progressButtonFontColor: UIColor = .white
            static let progressButtonStartColor: UIColor = UIColor(
                red: 0 / 255,
                green: 131 / 255,
                blue: 110 / 255,
                alpha: 1.0
            )
            static let progressButtonFinishColor: UIColor = UIColor(
                red: 0.91,
                green: 0.30,
                blue: 0.27,
                alpha: 1
            )
        }

        struct Layout {
            static let horizontalInset: CGFloat = 10

            static let headerVerticalInset: CGFloat = 10

            static let progressButtonWidth: CGFloat = 150
            static let progressButtonHeight: CGFloat = 50
            static let progressButtonBottomInset: CGFloat = 35
        }
    }
}
