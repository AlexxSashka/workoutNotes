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
        button.setImage(Constants.Data.saveButtonImage, for: .normal)
        button.tintColor = Constants.Colors.saveButtonColor

        return button
    }()

    private let titleField: TextFieldWithPaddings = {
        let field = TextFieldWithPaddings(insets: Constants.Layout.titleTextFieldPlaceholderInsets)

        field.backgroundColor = Constants.Colors.titleFieldBackgroundColor
        field.layer.cornerRadius = 15
        field.layer.borderWidth = Constants.Data.titleFieldBorderWidth
        field.layer.borderColor = Constants.Colors.titleFieldBorderColor.cgColor

        field.font = Constants.Data.titleFieldFont
        field.autocapitalizationType = .sentences

        field.attributedPlaceholder = NSAttributedString(
            string: L10n.Exercise.FormController.enterExerciseName,
            attributes: [
                .foregroundColor: Constants.Colors.titleFieldPlaceholderColor,
                .font: Constants.Data.titleFieldPlaceholderFont
            ]
        )

        return field
    }()

    private let descriptionView: UITextView = {
        let textView = UITextView()

        textView.backgroundColor = Constants.Colors.titleFieldBackgroundColor
        textView.layer.cornerRadius = 15
        textView.layer.borderWidth = 0.8
        textView.layer.borderColor = Constants.Colors.titleFieldBorderColor.cgColor

        textView.font = .systemFont(ofSize: 16, weight: .regular)
        textView.textContainerInset = Constants.Layout.descriptionViewTextInsets
        textView.autocapitalizationType = .sentences

        return textView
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

    private var editingExercise: ExerciseModel?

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
        view.backgroundColor = Constants.Colors.backgroundColor

        setupViews()
        setupMuscleButtons()
        updateMuscleButtonAppearance()

        setupTextField()

        updateSaveButtonState()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        setupNavigationBar()
    }

    func configure(exerciseModel: ExerciseModel) {
        editingExercise = exerciseModel
        titleField.text = exerciseModel.title
        descriptionView.text = exerciseModel.details

        if let image = exerciseModel.image {
            imageView.image = image
            imageView.isHidden = false
            addPhotoButton.isHidden = true
        }
        selectedMuscles = Set(exerciseModel.muscles)
    }

    // Setups

    private func setupNavigationBar() {
        if editingExercise == nil {
            navigationItem.title = L10n.Exercise.FormController.createExercise
        } else {
            navigationItem.title = "Редактировать"
        }

        navigationController?.hidesBarsOnSwipe = false

        navigationController?.navigationBar.titleTextAttributes = [
            .font: Constants.Data.navBarTitleFont,
            .foregroundColor: Constants.Colors.navBarTitleColor
        ]

        saveButton.addTarget(self, action: #selector(didTapSaveButton), for: .touchUpInside)
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: saveButton)
        updateSaveButtonState()
    }

    private func setupViews() {
        view.addSubview(titleField)
        view.addSubview(descriptionView)
        view.addSubview(imageView)
        view.addSubview(addPhotoButton)

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)

        addPhotoButton.addTarget(self, action: #selector(didTapAddPhotoButton), for: .touchUpInside)
    }

    private func setupTextField() {
        titleField.addTarget(
            self,
            action: #selector(titleFieldDidChange),
            for: .editingChanged
        )
        titleField.delegate = self
    }

    @objc
    private func titleFieldDidChange() {
        updateSaveButtonState()
    }

    @objc
    private func dismissKeyboard() {
        view.endEditing(true)
    }

    private func updateSaveButtonState() {
        let hasTitle = !(titleField.text ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty
        let isValid = hasTitle && !selectedMuscles.isEmpty

        saveButton.isEnabled = isValid
        saveButton.alpha = isValid ? 1.0 : 0.4
    }

    private func setupMuscleButtons() {
        for (index, muscle) in Muscle.allCases.enumerated() {
            let button = UIButton()

            button.setTitle(muscle.title, for: .normal)
            button.setTitleColor(.label, for: .normal)
            button.titleLabel?.font = Constants.Data.chipsFont
            button.layer.cornerRadius = Constants.Layout.chipsHeight / 2
            button.layer.borderColor = UIColor.systemGray4.cgColor
            button.layer.borderWidth = 0.5

            button.tag = index
            button.addTarget(self, action: #selector(didTapMuscle(_:)), for: .touchUpInside)

            view.addSubview(button)
            muscleButtons.append(button)
        }
    }

    private func updateMuscleButtonAppearance() {
        for button in muscleButtons {
            let muscle = Muscle.allCases[button.tag]
            let isSelected = selectedMuscles.contains(muscle)

            button.backgroundColor = isSelected ? .brown : .clear
            button.layer.borderColor = (isSelected ? UIColor.brown : UIColor.systemGray4).cgColor
            button.setTitleColor(isSelected ? .white : .label, for: .normal)
        }
    }

    // MARK: - Actions

    @objc
    private func didTapSaveButton() {
        let title = (titleField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty && !selectedMuscles.isEmpty else {
            return
        }

        let details = (descriptionView.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        if let exercise = editingExercise {
            exercise.title = title
            exercise.details = details
            exercise.muscles = Array(selectedMuscles)
            exercise.image = imageView.image
        } else {
            let exercise = ExerciseModel(
                title: title,
                details: details,
                muscles: Array(selectedMuscles)
            )
            exercise.image = imageView.image
            modelContext.insert(exercise)
        }

        do {
            try modelContext.save()
        } catch {
            print("Ошибка сохранения упражнения: \(error)")
        }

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

        updateMuscleButtonAppearance()
        updateSaveButtonState()
    }

    // MARK: - Layout

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        let width = view.bounds.width

        titleField.frame = .init(
            x: Constants.Layout.horizontalInsets,
            y: view.safeAreaInsets.top + 10,
            width: width - Constants.Layout.horizontalInsets * 2,
            height: Constants.Layout.titleHeight
        )

        descriptionView.frame = .init(
            x: Constants.Layout.horizontalInsets,
            y: titleField.frame.maxY + Constants.Layout.descriptionSpacing,
            width: width - Constants.Layout.horizontalInsets * 2,
            height: Constants.Layout.descriptionHeight
        )

        let contentMaxY: CGFloat
        if imageView.isHidden {
            addPhotoButton.frame = .init(
                x: Constants.Layout.horizontalInsets,
                y: descriptionView.frame.maxY + Constants.Layout.addPhotoButtonInset,
                width: width - Constants.Layout.horizontalInsets * 2,
                height: Constants.Layout.addPhotoButtonHeight
            )
            contentMaxY = addPhotoButton.frame.maxY
        } else {
            imageView.frame = .init(
                x: Constants.Layout.horizontalInsets,
                y: descriptionView.frame.maxY + Constants.Layout.imageSpacing,
                width: width - Constants.Layout.horizontalInsets * 2,
                height: Constants.Layout.imageHeight
            )
            contentMaxY = imageView.frame.maxY
        }

        layoutMuscleButtons(
            startY: contentMaxY + Constants.Layout.muscleButtonsSpacing,
            contentWidth: width - Constants.Layout.horizontalInsets * 2
        )
    }

    private func layoutMuscleButtons(startY: CGFloat, contentWidth: CGFloat) {
        var x = Constants.Layout.horizontalInsets
        var y = startY

        for (index, muscle) in Muscle.allCases.enumerated() {
            let button = muscleButtons[index]

            let textWidth = (muscle.title as NSString).size(withAttributes: [.font: Constants.Data.chipsFont]).width
            let chipWidth = textWidth + Constants.Layout.chipsInnerHorizontalPaddings * 2

            if x + chipWidth > contentWidth + Constants.Layout.horizontalInsets {
                x = Constants.Layout.horizontalInsets
                y += Constants.Layout.chipsHeight + Constants.Layout.chipsHorizontalSpacing
            }

            button.frame = CGRect(
                x: x,
                y: y,
                width: chipWidth,
                height: Constants.Layout.chipsHeight
            )
            x += chipWidth + Constants.Layout.chipsHorizontalSpacing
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
                self?.addPhotoButton.isHidden = true
                self?.view.setNeedsLayout()
            }
        }
    }
}

    // MARK: - TextField Delegate

extension AddExercisesFormController: UITextFieldDelegate {
    func textFieldShouldReturn(
        _ textField: UITextField
    ) -> Bool {
        textField.resignFirstResponder()

        return true
    }
}

    // MARK: - Constants

private extension AddExercisesFormController {

    private struct Constants {
        struct Data {
            static let titleFieldFont: UIFont = .systemFont(ofSize: 18, weight: .medium)
            static let titleFieldBorderWidth: CGFloat = 0.8
            static let titleFieldPlaceholderFont: UIFont = .systemFont(ofSize: 18, weight: .medium)

            static let navBarTitleFont: UIFont = UIFont(
                descriptor: UIFont.systemFont(ofSize: 24, weight: .bold)
                    .fontDescriptor.withDesign(.rounded)
                    ?? UIFont.systemFont(ofSize: 24, weight: .bold).fontDescriptor,
                size: 24
            )

            static let saveButtonImage: UIImage = UIImage(
                systemName: "checkmark",
                withConfiguration: UIImage.SymbolConfiguration(
                    pointSize: 20,
                    weight: .bold
                )
            )!

            static let chipsFont: UIFont = .systemFont(ofSize: 15, weight: .medium)
        }

        struct Layout {
            static let titleTextFieldPlaceholderInsets: UIEdgeInsets = .init(
                top: .zero,
                left: 15,
                bottom: .zero,
                right: 15
            )

            static let descriptionViewTextInsets: UIEdgeInsets = UIEdgeInsets(
                top: 7,
                left: 5,
                bottom: 7,
                right: 5
            )

            static let horizontalInsets: CGFloat = 15
            static let titleHeight: CGFloat = 55

            static let descriptionSpacing: CGFloat = 15
            static let descriptionHeight: CGFloat = 150

            static let imageSpacing: CGFloat = 15
            static let imageHeight: CGFloat = 70

            static let addPhotoButtonInset: CGFloat = 15
            static let addPhotoButtonSpacing: CGFloat = 10
            static let addPhotoButtonHeight: CGFloat = 40

            static let muscleButtonsSpacing: CGFloat = 15

            static let chipsInnerHorizontalPaddings: CGFloat = 15
            static let chipsHorizontalSpacing: CGFloat = 8
            static let chipsHeight: CGFloat = 36
        }

        struct Colors {
            static let backgroundColor: UIColor = .secondarySystemBackground

            static let navBarTitleColor: UIColor = .white
            static let saveButtonColor: UIColor = .white

            static let titleFieldBackgroundColor: UIColor = UIColor(
                red: 32 / 255,
                green: 35 / 255,
                blue: 44 / 255,
                alpha: 1.0
            )
            static let titleFieldPlaceholderColor: UIColor = UIColor(
                red: 169 / 255,
                green: 174 / 255,
                blue: 189 / 255,
                alpha: 1.0
            )
            static let titleFieldBorderColor: UIColor = UIColor(
                red: 58 / 255,
                green: 63 / 255,
                blue: 77 / 255,
                alpha: 1.0
            )
        }
    }
}

final class TextFieldWithPaddings: UITextField {

    private let insets: UIEdgeInsets

    init(insets: UIEdgeInsets) {
        self.insets = insets
        super.init(frame: .zero)
    }

    override func textRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: insets)
    }

    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: insets)
    }

    override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: insets)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
