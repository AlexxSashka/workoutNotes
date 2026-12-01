//
//  Created by Gryaznoy Alexander on 20.11.2026.
//

import SwiftData

@Model
final class WorkoutExerciseModel {
    @Relationship(deleteRule: .deny) var exercise: ExerciseModel
    @Relationship(deleteRule: .cascade) var approaches: [ApproachModel]

    init(
        exercise: ExerciseModel
    ) {
        self.exercise = exercise
        self.approaches = []
    }
}
