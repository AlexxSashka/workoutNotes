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

        navigationController?.pushViewController(addExerciseFormController, animated: true)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        setupController()
        setupAddExerciseButton()
    }

    // MARK: - Setups

    private func setupController() {

        title = "Exercises"
        view.backgroundColor = .secondarySystemBackground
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
