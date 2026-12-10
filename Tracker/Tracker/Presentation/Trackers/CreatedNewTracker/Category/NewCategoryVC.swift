import UIKit

final class NewCategoryViewController: UIViewController {
    //MARK: - Layout Properties
    private let background = UIColor(resource: .whiteDay)
    
    private let titleLabel = UILabel()
    private let screenTitle: String
    
    private let categoryNameTextField = UITextField()
    private let textFieldPlaceholder = TranslateConstant.enterCategoryName
    private let textFieldBackground = UIColor(resource: .backgroundDay)
    private let textFieldPadding = 16.0
    private let textFieldFont = UIFont.systemFont(ofSize: 17, weight: .regular)

    private let textFieldHeight = 75.0
    private let cornerRadius = 16.0
    
    private let createCategoryButton = UIButton()
    private let buttonHeight = 60.0
    private let buttonActiveBackground = UIColor(resource: .blackDay)
    private let buttonDisabledBackground = UIColor(resource: .ypGray)
    private let buttonText = TranslateConstant.done
    private let buttonFont = UIFont.systemFont(ofSize: 16, weight: .medium)
    private let buttonTextColor = UIColor(resource: .whiteDay)
    
    //MARK: - Properties
    
    private let viewModel: CategoryViewModel
    private let initialCategoryTitle: String?
    
    //MARK: - Init
    
    init(viewModel: CategoryViewModel,
         screenTitle: String = TranslateConstant.newCategory,
         initialCategoryTitle: String? = nil) {
        self.viewModel = viewModel
        self.initialCategoryTitle = initialCategoryTitle
        self.screenTitle = screenTitle
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        nil
    }
    
    //MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        configView()
        bindViewModel()
        
        if let initialCategoryTitle {
            categoryNameTextField.text = initialCategoryTitle
            viewModel.categoryNameChanged(initialCategoryTitle)
        }
    }
    
    //MARK: - Private Methods
    
    private func bindViewModel() {
        viewModel.onCreateButtonStateChanged = { [weak self] isEnabled in
            self?.updateCreateButtonState(isEnabled: isEnabled)
        }

        viewModel.onCategoryCreated = { [weak self] in
            self?.dismiss(animated: true)
        }
    }
    
    private func createButtonDidTap() {
        viewModel.createCategory()
    }
    
    private func updateCreateButtonState(isEnabled: Bool) {
        createCategoryButton.isEnabled = isEnabled
        createCategoryButton.backgroundColor = isEnabled ? buttonActiveBackground : buttonDisabledBackground
    }
    
    @objc private func textFieldDidChange(_ sender: UITextField) {
        viewModel.categoryNameChanged(sender.text ?? "")
    }
}

//MARK: - Layout

extension NewCategoryViewController {
    private func configView() {
        navigationItem.title = screenTitle
        
        configTableView()
        configButton()
    }
    
    
    private func configTableView() {
        categoryNameTextField.placeholder = textFieldPlaceholder
        categoryNameTextField.backgroundColor = textFieldBackground
        categoryNameTextField.font = textFieldFont
        categoryNameTextField.layer.cornerRadius = cornerRadius
        categoryNameTextField.layer.masksToBounds = true
        
        categoryNameTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: textFieldPadding, height: 0))
        categoryNameTextField.leftViewMode = .always
        
        categoryNameTextField.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(categoryNameTextField)
        
        NSLayoutConstraint.activate([
            categoryNameTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            categoryNameTextField.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            categoryNameTextField.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            categoryNameTextField.heightAnchor.constraint(equalToConstant: textFieldHeight)
        ])
        
        categoryNameTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
    }
    
    private func configButton() {
        createCategoryButton.setTitle(buttonText, for: .normal)
        createCategoryButton.titleLabel?.font = buttonFont
        createCategoryButton.setTitleColor(buttonTextColor, for: .normal)
        createCategoryButton.backgroundColor = buttonDisabledBackground
        createCategoryButton.layer.cornerRadius = cornerRadius
        createCategoryButton.layer.masksToBounds = true
        
        createCategoryButton.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(createCategoryButton)
        
        NSLayoutConstraint.activate([
            createCategoryButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            createCategoryButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            createCategoryButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            createCategoryButton.heightAnchor.constraint(equalToConstant: buttonHeight)
        ])
        
        createCategoryButton.addAction(UIAction { [weak self] _ in
            self?.createButtonDidTap()
        }, for: .touchUpInside)
    }
}
