//
//  Created by Gryaznoy Alexander on 17.11.2026.
//

import UIKit
import SwiftData

class ExercisesController: UIViewController {

    // MARK: - Subviews

    let addExerciseButton: UIButton = {
        let button = UIButton()

        let imageConfig = UIImage.SymbolConfiguration(pointSize: 24, weight: .bold)
        let image = UIImage(systemName: "plus", withConfiguration: imageConfig)

        button.setImage(image, for: .normal)
        button.tintColor = .white

        return button
    }()

    // MARK: - Properties

    let modelContext: ModelContext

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

        setupNavBarTitle()
        setupAddExerciseButton()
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

    // MARK: - Layout

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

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
