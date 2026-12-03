import Foundation

enum L10n {
    enum Workout {
        static let alertAddTitle = value("workout_alert_add_workout")
        static let alertEditTitle = value("workout_alert_edit_workout")
        static let alertPlaceholder = value("workout_alert_placeholder")
        static let alertAddButton = value("workout_alert_button_add")
        static let alertCancelButton = value("workout_alert_button_cancel")
        static let alertSaveButton = value("workout_alert_button_save")

        static let contextMenuEditButton = value("workout_contextMenu_button_edit")
        static let contextMenuDeleteButton = value("workout_contextMenu_button_delete")
    }

    private static func value(_ key: String) -> String {
        NSLocalizedString(key, bundle: .main, comment: "")
    }
}
