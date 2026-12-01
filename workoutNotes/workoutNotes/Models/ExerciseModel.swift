//
//  Created by Gryaznoy Alexander on 25.11.2026.
//

import SwiftData
import Foundation
import UIKit

@Model
final class ExerciseModel {
    var title: String
    var details: String?
    var muscles: [Muscle]

    @Attribute(.externalStorage) var imageData: Data?
    var image: UIImage? {
        get { imageData.flatMap(UIImage.init(data:)) }
        set { imageData = newValue?.jpegData(compressionQuality: 0.8) }
    }

    init(
        title: String,
        details: String?,
        muscles: [Muscle] = [],
        imageData: Data? = nil
    ) {
        self.title = title
        self.details = details
        self.muscles = muscles
        self.imageData = imageData
    }
}

enum Muscle: String, CaseIterable, Codable {
    case chest
    case back
    case shoulders
    case biceps
    case triceps
    case forearms
    case abs
    case legs

    var title: String {
        switch self {
        case .chest: return "Грудь"
        case .back: return "Спина"
        case .shoulders: return "Плечи"
        case .biceps: return "Бицепс"
        case .triceps: return "Трицепс"
        case .forearms: return "Предплечья"
        case .abs: return "Пресс"
        case .legs: return "Ноги"
        }
    }
}
