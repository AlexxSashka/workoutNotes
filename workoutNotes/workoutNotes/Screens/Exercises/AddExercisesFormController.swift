//
//  Created by Gryaznoy Alexander on 25.11.2026.
//

import UIKit
import SwiftData
import PhotosUI

final class AddExercisesFormController: UIViewController {

    // MARK: - Subviews

    private let saveButton: UIButton = {
        let button = UIButton()

        let imageConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .bold)
        let image = UIImage(systemName: "checkmark", withConfiguration: imageConfig)

        button.setImage(image, for: .normal)
        button.tintColor = .white

        return button
    }()

    private let titleField: UITextField = {
        let field = UITextField()
        field.placeholder = L10n.Exercise.FormController.enterExerciseName
        field.borderStyle = .roundedRect
        field.autocapitalizationType = .sentences

        return field
    }()

    private let descriptionView: UITextView = {
        let view = UITextView()
        view.font = .systemFont(ofSize: 16)
        view.layer.cornerRadius = 8
        view.layer.borderWidth = 0.8
        view.layer.borderColor = UIColor.gray.cgColor
        view.autocapitalizationType = .sentences

        return view
    }()

    let imageView: UIImageView = {
        let view = UIImageView()
        view.contentMode = .scaleAspectFill
        view.clipsToBounds = true
        view.layer.cornerRadius = 8
        view.backgroundColor = .systemGray3
        view.isHidden = true

        return view
    }()

    let addPhotoButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = L10n.Exercise.FormController.addPhoto
        config.image = UIImage(systemName: "photo")
        config.imagePadding = 6
        config.baseBackgroundColor = .systemGray3

        return UIButton(configuration: config)
    }()

    private var muscleButtons: [UIButton] = []

    // MARK: - Properties

    private let modelContext: ModelContext
    private var selectedMuscles: Set<Muscle> = []

    // MARK: - Init

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        setupNavigationBar()
        setupTitleField()
        setupDescriptionField()

        setupAddPhotoButton()
        setupImageView()
        setupMuscleButtons()
    }

    // Setups

    private func setupNavigationBar() {
        navigationItem.title = L10n.Exercise.FormController.createExercise

        saveButton.addTarget(self, action: #selector(didTapSaveButton), for: .touchUpInside)
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: saveButton)
    }

    private func setupTitleField() {
        view.addSubview(titleField)
    }

    private func setupDescriptionField() {
        view.addSubview(descriptionView)
    }

    private func setupImageView() {
        view.addSubview(imageView)
    }

    private func setupAddPhotoButton() {
        addPhotoButton.addTarget(self, action: #selector(didTapAddPhotoButton), for: .touchUpInside)

        view.addSubview(addPhotoButton)
    }

    private func setupMuscleButtons() {
        for (index, muscle) in Muscle.allCases.enumerated() {
            let button = UIButton()

            button.setTitle(muscle.title, for: .normal)
            button.setTitleColor(.label, for: .normal)
            button.titleLabel?.font = Constants.chipsFont
            button.layer.cornerRadius = Constants.chipsHeight / 2
            button.layer.borderColor = UIColor.systemGray4.cgColor
            button.layer.borderWidth = 1

            button.tag = index
            button.addTarget(self, action: #selector(didTapMuscle(_:)), for: .touchUpInside)

            view.addSubview(button)
            muscleButtons.append(button)
        }
    }

    // MARK: - Actions

    @objc
    private func didTapSaveButton() {
        // тут надо добавить сохранение
        navigationController?.popViewController(animated: true)
    }

    @objc
    private func didTapAddPhotoButton() {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = 1

        let pickerController = PHPickerViewController(configuration: config)
        pickerController.delegate = self

        present(pickerController, animated: true)
    }

    @objc
    private func didTapMuscle(_ sender: UIButton) {
        let muscle = Muscle.allCases[sender.tag]

        if selectedMuscles.contains(muscle) {
            selectedMuscles.remove(muscle)
        } else {
            selectedMuscles.insert(muscle)
        }

        let isSelected = selectedMuscles.contains(muscle)

        sender.backgroundColor = isSelected ? .brown : .clear
        sender.layer.borderColor = (isSelected ? UIColor.brown : UIColor.systemGray4).cgColor
        sender.setTitleColor(isSelected ? .white : .label, for: .normal)
    }

    // MARK: - Layout

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        let width = view.bounds.width

        titleField.frame = .init(
            x: Constants.horizontalPadding,
            y: view.safeAreaInsets.top + 10,
            width: width - Constants.horizontalPadding * 2,
            height: Constants.titleHeight
        )

        descriptionView.frame = .init(
            x: Constants.horizontalPadding,
            y: titleField.frame.maxY + Constants.descriptionSpacing,
            width: width - Constants.horizontalPadding * 2,
            height: Constants.descriptionHeight
        )

        imageView.frame = .init(
            x: Constants.horizontalPadding,
            y: descriptionView.frame.maxY + Constants.imageSpacing,
            width: width - Constants.horizontalPadding * 2,
            height: Constants.imageHeight
        )

        addPhotoButton.frame = .init(
            x: Constants.horizontalPadding,
            y: imageView.frame.maxY,
            width: width - Constants.horizontalPadding * 2,
            height: Constants.addPhotoButtonHeight
        )

        layoutMuscleButtons(
            startY: addPhotoButton.frame.maxY + Constants.muscleButtonsSpacing,
            contentWidth: width - Constants.horizontalPadding * 2
        )
    }

    private func layoutMuscleButtons(startY: CGFloat, contentWidth: CGFloat) {
        var x = Constants.horizontalPadding
        var y = startY

        for (index, muscle) in Muscle.allCases.enumerated() {
            let button = muscleButtons[index]

            let textWidth = (muscle.title as NSString).size(withAttributes: [.font: Constants.chipsFont]).width
            let chipWidth = textWidth + Constants.chipsInnerHorizontalPaddings * 2

            if x + chipWidth > contentWidth + Constants.horizontalPadding {
                x = Constants.horizontalPadding
                y += Constants.chipsHeight + Constants.chipsHorizontalSpacing
            }

            button.frame = CGRect(
                x: x,
                y: y,
                width: chipWidth,
                height: Constants.chipsHeight
            )
            x += chipWidth + Constants.chipsHorizontalSpacing
        }
    }
}

    // MARK: - AddPhotoPicker delegate

extension AddExercisesFormController: PHPickerViewControllerDelegate {
    func picker(
        _ picker: PHPickerViewController,
        didFinishPicking results: [PHPickerResult]
    ) {
        picker.dismiss(animated: true)

        guard
            let provider = results.first?.itemProvider,
            provider.canLoadObject(ofClass: UIImage.self)
        else {
            return
        }

        provider.loadObject(ofClass: UIImage.self) { [weak self] image, _ in
            DispatchQueue.main.async {
                guard let image = image as? UIImage else { return }
                self?.imageView.image = image
                self?.imageView.isHidden = false
            }
        }
    }
}

    // MARK: - Constants

private extension AddExercisesFormController {

    private struct Constants {
        static let horizontalPadding: CGFloat = 10
        static let titleHeight: CGFloat = 40

        static let descriptionSpacing: CGFloat = 15
        static let descriptionHeight: CGFloat = 100

        static let imageSpacing: CGFloat = 15
        static let imageHeight: CGFloat = 70

        static let addPhotoButtonSpacing: CGFloat = 10
        static let addPhotoButtonHeight: CGFloat = 40

        static let muscleButtonsSpacing: CGFloat = 15
        static let chipsFont: UIFont = .systemFont(ofSize: 15, weight: .medium)
        static let chipsInnerHorizontalPaddings: CGFloat = 8
        static let chipsHorizontalSpacing: CGFloat = 8
        static let chipsHeight: CGFloat = 36
    }
}
