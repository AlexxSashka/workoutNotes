//
//  Created by Gryaznoy Alexander on 17.11.2026.
//

import UIKit
import SwiftData

class MainTabBarController: UITabBarController {

    // MARK: - Properties

    private let modelContext: ModelContext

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
    
    override func viewDidLoad() {
        super.viewDidLoad()

        setupTabs()
    }

    // MARK: - Setups

    private func setupTabs() {
        let workoutController = UINavigationController(
            rootViewController: WorkoutController(
                modelContext: modelContext
            )
        )
        workoutController.tabBarItem.image = Constants.workoutControllerImage
        workoutController.tabBarItem.title = "Workouts"

        let exercisesController = UINavigationController(
            rootViewController: ExercisesController(
                modelContext: modelContext
            ))
        exercisesController.tabBarItem.image = Constants.exercisesControllerImage
        exercisesController.tabBarItem.title = "Exercises"

        viewControllers = [workoutController, exercisesController]
    }
}

    // MARK: - Constants

private extension MainTabBarController {
    private struct Constants {
        static let workoutControllerImage = UIImage(systemName: "figure.highintensity.intervaltraining")
        static let exercisesControllerImage = UIImage(systemName: "dumbbell")
    }

}
