import Foundation

enum L10n {
    enum Workout {
        enum Alert {
            static let addWorkout = value("workout_alert_add_workout")
            static let editWorkout = value("workout_alert_edit_workout")
            static let nameOfWorkout = value("workout_alert_placeholder")
            static let add = value("workout_alert_button_add")
            static let cancel = value("workout_alert_button_cancel")
            static let save = value("workout_alert_button_save")
        }

        enum ContextMenu {
            static let edit = value("workout_contextMenu_button_edit")
            static let delete = value("workout_contextMenu_button_delete")
        }

        enum PlaceHolder {
            static let createFirstWorkout = value("workout_placeholder_label_create_first_workout")
            static let addWorkout = value("")
        }

        enum DetailController {
            static let edit = value("alert_controller_edit_title")
            static let workoutName = value("alert_controller_placeholder_workout_name")
            static let save = value("alert_controller_save_action")
            static let cancel = value("alert_controller_cancel_action")

            static let startWorkout = value("progress_button_start_workout")
            static let finishWorkout = value("progress_button_finish_workout")
        }
    }

    enum Exercise {
        enum FormController {
            static let enterExerciseName = value("exercise_formController_titleField_placeholder_input_workout_name")
            static let addPhoto = value("exercise_formController_button_addPhoto")
            static let createExercise = value("exercise_formController_navBarTitle_createExercise")
        }
    }

    enum Muscle {
        static let chest = value("muscle_chest")
        static let back = value("muscle_back")
        static let shoulders = value("muscle_shoulders")
        static let biceps = value("muscle_biceps")
        static let triceps = value("muscle_triceps")
        static let forearms = value("muscle_forearms")
        static let abs = value("muscle_abs")
        static let legs = value("muscle_legs")
    }

    private static func value(_ key: String) -> String {
        NSLocalizedString(key, bundle: .main, comment: "")
    }
}
