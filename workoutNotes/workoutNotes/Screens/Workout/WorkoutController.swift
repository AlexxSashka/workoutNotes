//
//  Created by Gryaznoy Alexander on 15.10.2026.
//

import UIKit
import SwiftData

class WorkoutController: UIViewController {

    // MARK: - Subviews

    let addWorkoutButton: UIButton = {
        let button = UIButton()

        let imageConfig = UIImage.SymbolConfiguration(pointSize: 24, weight: .bold)
        let image = UIImage(systemName: "plus", withConfiguration: imageConfig)

        button.setImage(image, for: .normal)
        button.tintColor = .white

        return button
    }()

    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = Constants.Data.backgroundColor

        collectionView.register(
            WorkoutCell.self,
            forCellWithReuseIdentifier: WorkoutCell.reuseIdentifier
        )

        return collectionView
    }()

    private lazy var placeholderView = WorkoutPlaceholderView() { [weak self] in
        self?.didTapAddWorkoutButton()
    }

    private let modelContext: ModelContext
    private var workouts: [WorkoutModel] = []
    private let sizingCell = WorkoutCell()

    init(
        modelContext: ModelContext
    ) {
        self.modelContext = modelContext
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = Constants.Data.backgroundColor
        setupNavigationBar()
        setupCollectionView()
        setupPlaceholder()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        loadWorkouts()
        setupNavBarTitle()
    }

    // MARK: - Layout

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        collectionView.frame = .init(
            origin: .zero,
            size: .init(
                width: view.bounds.width,
                height: view.bounds.height
            )
        )

        placeholderView.frame = .init(
            x: view.frame.width / 2 - 150,
            y: view.frame.height / 2 - 150,
            width: 300,
            height: 200
        )
    }

    // MARK: - Setups

    private func setupNavBarTitle() {
        navigationController?.hidesBarsOnSwipe = true

        navigationController?.navigationBar.titleTextAttributes = [
            .font: Constants.navBarTitleFont,
            .foregroundColor: Constants.navBarTitleColor
        ]
    }

    private func setupNavigationBar() {
        title = Constants.navBarTitle

        addWorkoutButton.addTarget(
            self,
            action: #selector(didTapAddWorkoutButton),
            for: .touchUpInside
        )
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: addWorkoutButton)
    }

    private func setupCollectionView() {
        collectionView.dataSource = self
        collectionView.delegate = self

        view.addSubview(collectionView)
    }

    private func setupPlaceholder() {
        placeholderView.isHidden = true
        view.addSubview(placeholderView)
    }

    @objc
    private func didTapAddWorkoutButton() {
        let alertController = UIAlertController(
            title: L10n.Workout.Alert.addWorkout,
            message: nil,
            preferredStyle: .alert
        )

        alertController.addTextField { textField in
            textField.placeholder = L10n.Workout.Alert.nameOfWorkout
            textField.autocapitalizationType = .sentences
        }

        let addAction = UIAlertAction(
            title: L10n.Workout.Alert.add,
            style: .default
        ) { [weak self] _ in

            guard
                let self,
                let addText = alertController.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                !addText.isEmpty
            else {
                return
            }

            let workout = WorkoutModel(
                workoutTitle: addText,
                createWorkoutDate: .now
            )

            modelContext.insert(workout)

            do {
                try modelContext.save()
                loadWorkouts()
            } catch {
                print("Error of adding: \(error)")
            }
        }
        let cancelAction = UIAlertAction(title: L10n.Workout.Alert.cancel, style: .cancel)

        alertController.addAction(addAction)
        alertController.addAction(cancelAction)

        present(alertController, animated: true)
    }
}

// MARK: - Data Source

extension WorkoutController: UICollectionViewDataSource{

    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        return workouts.count
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {

        guard
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: WorkoutCell.reuseIdentifier,
                for: indexPath
            ) as? WorkoutCell
        else {
            return UICollectionViewCell()
        }
        cell.configure(workoutModel: workouts[indexPath.item])

        return cell
    }
}

// MARK: - Delegate

extension WorkoutController: UICollectionViewDelegateFlowLayout {

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let width = view.bounds.width - Constants.cellHorizontalPadding * 2
        sizingCell.configure(workoutModel: workouts[indexPath.item])

        return sizingCell.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
    }

    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        let detailController = WorkoutDetailController(
            modelContext: modelContext,
            workout: workouts[indexPath.item]
        )
        detailController.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(detailController, animated: true)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        contextMenuConfigurationForItemAt indexPath: IndexPath,
        point: CGPoint
    ) -> UIContextMenuConfiguration? {

        return UIContextMenuConfiguration(
            identifier: nil,
            previewProvider: nil
        ) { [weak self] _ in

            let editAction = UIAction(
                title: L10n.Workout.ContextMenu.edit,
                image: UIImage(systemName: "pencil")
            ) { [weak self] _ in

                let workout = self?.workouts[indexPath.item]
                let oldTitle = workout?.workoutTitle

                let alertController = UIAlertController(
                    title: L10n.Workout.Alert.editWorkout,
                    message: nil,
                    preferredStyle: .alert
                )

                alertController.addTextField { textField in
                    textField.placeholder = L10n.Workout.Alert.nameOfWorkout
                    textField.autocapitalizationType = .sentences
                    textField.text = oldTitle
                }

                let saveAction = UIAlertAction(
                    title: L10n.Workout.Alert.save,
                    style: .default
                ) { [weak self] _ in

                    guard
                        let self,
                        let newTitle = alertController.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                        !newTitle.isEmpty, // добавить в данном случае алерт с предложением удалить тренировку
                        oldTitle != newTitle
                    else {
                        return
                    }

                    workout?.workoutTitle = newTitle

                    do {
                        try self.modelContext.save()
                        self.collectionView.reloadItems(at: [indexPath])
                    } catch {
                        print("Can't change the name: \(error)")
                    }
                }

                let cancelAction = UIAlertAction(title: L10n.Workout.Alert.cancel, style: .cancel)

                alertController.addAction(saveAction)
                alertController.addAction(cancelAction)

                self?.present(alertController, animated: true)
            }

            let deleteAction = UIAction(
                title: L10n.Workout.ContextMenu.delete,
                image: UIImage(systemName: "trash.fill"),
                attributes: .destructive
            ) { [weak self] _ in
                self?.deleteWorkout(indexPath: indexPath)
            }

            return UIMenu(
                title: "",
                children: [editAction, deleteAction]
            )
        }
    }
}

// MARK: - Work with SwiftData

private extension WorkoutController {

    private func loadWorkouts() {
        let descriptor = FetchDescriptor<WorkoutModel>(
            sortBy: [SortDescriptor(\.createWorkoutDate, order: .reverse)]
        )
        workouts = (try? modelContext.fetch(descriptor)) ?? []
        collectionView.reloadData()
        placeholderView.isHidden = !workouts.isEmpty
    }

    private func deleteWorkout(indexPath: IndexPath) {

        let workout = workouts[indexPath.item]

        modelContext.delete(workout)

        do {
            try modelContext.save()
            workouts.remove(at: indexPath.item)
            collectionView.deleteItems(at: [indexPath])

            placeholderView.isHidden = !workouts.isEmpty
        } catch {
            print("Delete error: \(error)")
        }
    }
}

private extension WorkoutController {
    private struct Constants {
        struct Data {
            static let backgroundColor: UIColor = .secondarySystemBackground
        }

        struct Layout {

        }

        static let navBarTitle: String = "Workouts"
        static let navBarTitleColor: UIColor = UIColor(
            red: 250 / 255,
            green: 249 / 255,
            blue: 246 / 255,
            alpha: 1.0
        )
        static let navBarTitleFont: UIFont = UIFont(
            descriptor: UIFont.systemFont(ofSize: 34, weight: .bold)
                .fontDescriptor.withDesign(.rounded)
                ?? UIFont.systemFont(ofSize: 34, weight: .bold).fontDescriptor,
            size: 34
        )

        static let cellHorizontalPadding: CGFloat = 20
    }
}
