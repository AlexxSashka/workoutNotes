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
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        loadExercises()
        setupNavBarTitle()
    }

    private func loadExercises() {
        let descriptor = FetchDescriptor<ExerciseModel>()

        exercises = (try? modelContext.fetch(descriptor)) ?? []
        collectionView.reloadData()
    }

    // MARK: - Setups

    private func setupNavBarTitle() {
        title = "Exercises"
        navigationController?.hidesBarsOnSwipe = true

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
        return exercises.count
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
        cell.configure(exerciseModel: exercises[indexPath.item])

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
        CGSize(
            width: view.bounds.width - 10 * 2,
            height: 80
        ) // надо будет сделать нормальный расчет
    }

    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        print("Жопа")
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

        }
    }
}
