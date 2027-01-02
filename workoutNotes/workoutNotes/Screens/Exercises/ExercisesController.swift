//
//  Created by Gryaznoy Alexander on 17.11.2026.
//

import UIKit
import SwiftData

class ExercisesController: UIViewController {

    // MARK: - Subviews

    private let addExerciseButton: UIButton = {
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
        collectionView.backgroundColor = .secondarySystemBackground

        collectionView.register(
            ExerciseCell.self,
            forCellWithReuseIdentifier: ExerciseCell.reuseIdentifier
        )

        return collectionView
    }()

    // MARK: - Properties

    let modelContext: ModelContext

    private var exercises: [ExerciseModel] = []
    private var filteredExercises: [ExerciseModel] = []

    private let sizingCell = ExerciseCell()

    private let searchController = UISearchController(searchResultsController: nil)
    private var isSearching: Bool {
        searchController.isActive && !(searchController.searchBar.text ?? "").isEmpty
    }
    private var displayedExercises: [ExerciseModel] {
        isSearching ? filteredExercises : exercises
    }


    // MARK: - Init

    init(
        modelContext: ModelContext
    ) {
        self.modelContext = modelContext
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Actions

    @objc
    private func didTapAddExercise() {
        let addExerciseFormController = AddExercisesFormController(modelContext: modelContext)
        addExerciseFormController.hidesBottomBarWhenPushed = true

        navigationController?.pushViewController(addExerciseFormController, animated: true)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .secondarySystemBackground

        setupAddExerciseButton()
        setupCollectionView()
        setupSearchController()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        loadExercises()
        setupNavBarTitle()
    }

    // MARK: - Setups

    private func setupNavBarTitle() {
        title = "Exercises"

        navigationController?.navigationBar.titleTextAttributes = [
            .font: Constants.Data.navBarTitleFont,
            .foregroundColor: Constants.Data.navBarTitleColor
        ]
    }

    private func setupAddExerciseButton() {

        addExerciseButton.addTarget(
            self,
            action: #selector(didTapAddExercise),
            for: .touchUpInside
        )
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: addExerciseButton)
    }

    private func setupCollectionView() {
        collectionView.dataSource = self
        collectionView.delegate = self

        view.addSubview(collectionView)
    }

    private func setupSearchController() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Поиск упражнений"
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = false
    }

    // MARK: - Layout

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        collectionView.frame = .init(
            origin: .zero,
            size: view.bounds.size
        )
    }
}

// MARK: - Data Source

extension ExercisesController: UICollectionViewDataSource {

    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        return displayedExercises.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {

        guard
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: ExerciseCell.reuseIdentifier,
                for: indexPath
            ) as? ExerciseCell
        else {
            return UICollectionViewCell()
        }
        cell.configure(exerciseModel: displayedExercises[indexPath.item])

        return cell
    }
}

// MARK: - Delegate

extension ExercisesController: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let width = view.bounds.width - Constants.Layout.horizontalPadding * 2
        sizingCell.configure(exerciseModel: displayedExercises[indexPath.item])

        return sizingCell.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
    }

    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        print("Жопа")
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
                title: "Редактировать",
                image: UIImage(systemName: "pencil")
            ) { [weak self] _ in
                guard let self else {
                    return
                }
                let controller = AddExercisesFormController(modelContext: modelContext)
                let exercise = displayedExercises[indexPath.item]
                controller.configure(exerciseModel: exercise)
                controller.hidesBottomBarWhenPushed = true

                navigationController?.pushViewController(controller, animated: true)
            }

            let deleteAction = UIAction(
                title: "Удалить",
                image: UIImage(systemName: "trash.fill"),
                attributes: .destructive
            ) { [weak self] _ in
                self?.deleteExercise(indexPath: indexPath)
            }

            return UIMenu(
                title: "",
                children: [editAction, deleteAction]
            )
        }
    }
}

// MARK - Work with SwiftData

extension ExercisesController {
    private func loadExercises() {
        let descriptor = FetchDescriptor<ExerciseModel>()

        exercises = (try? modelContext.fetch(descriptor)) ?? []
        collectionView.reloadData()
    }

    private func deleteExercise(indexPath: IndexPath) {
        let exercise = displayedExercises[indexPath.item]
        modelContext.delete(exercise)

        do {
            try modelContext.save()

            if isSearching {
                filteredExercises.remove(at: indexPath.item)
                if let index = exercises.firstIndex(where: { $0 === exercise}) {
                    exercises.remove(at: index)
                }
            } else {
                exercises.remove(at: indexPath.item)
            }
            collectionView.deleteItems(at: [indexPath])
        } catch {
            print("Delete error \(error)")
        }
    }
}

// MARK: - Search Controller

extension ExercisesController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        let text = searchController.searchBar.text?.lowercased() ?? ""
        filteredExercises = exercises.filter { $0.title.lowercased().contains(text) }
        collectionView.reloadData()
    }
}

private extension ExercisesController {
    private struct Constants {
        struct Data {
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
        }

        struct Layout {
            static let horizontalPadding: CGFloat = 20
        }
    }
}
