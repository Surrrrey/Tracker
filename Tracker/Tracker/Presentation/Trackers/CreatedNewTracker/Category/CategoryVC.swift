import UIKit

final class CategoryViewController: UIViewController {
    //MARK: - Layout Properties
    private let background = UIColor(resource: .whiteDay)
    
    private let titleLabel = UILabel()
    private let titleText = TranslateConstant.category
    
    private let categoriesTableView = UITableView(frame: .zero, style: .plain)
    private var tableHeightConstraint: NSLayoutConstraint?
    private let tableViewCellHeight = 75.0
    private let cornerRadius = 16.0
    
    private let addCategoryButton = UIButton()
    private let buttonHeight = 60.0
    private let buttonBackground = UIColor(resource: .blackDay)
    private let buttonText = TranslateConstant.categoryCreate
    private let buttonFont = UIFont.systemFont(ofSize: 16, weight: .medium)
    private let buttonTextColor = UIColor(resource: .whiteDay)
    
    //MARK: - Properties
    
    private let viewModel: CategoryViewModel
    
    var onCategoryPicked: ((TrackerCategory) -> Void)?
    
    private let preselectedTitle: String?
    
    //MARK: - Init
    
    init(preselectedTitle: String?) {
        self.preselectedTitle = preselectedTitle
        self.viewModel = CategoryViewModel(store: TrackerCategoryStore())
        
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
        
        viewModel.preselectCategory(with: preselectedTitle)
        viewModel.fetchCategories()
    }
    
    //MARK: - Private Methods
    
    private func bindViewModel() {
        viewModel.onCategoriesUpdated = { [weak self] in
            guard let self else { return }
            self.categoriesTableView.reloadData()
            self.tableHeightConstraint?.constant =
            self.tableViewCellHeight * Double(self.viewModel.categoriesCount())
        }
        
        viewModel.onCategorySelected = { [weak self] category in
            self?.onCategoryPicked?(category)
            self?.dismiss(animated: true)
        }
        
        viewModel.onCategoryCreated = { [weak self] in
            self?.dismiss(animated: true)
        }
        
        viewModel.onEditCategory = { [weak self] title in
            guard let self else { return }
            
            let editViewModel = CategoryViewModel(store: TrackerCategoryStore())
            editViewModel.startEditing(categoryTitle: title)
            
            let editVC = NewCategoryViewController(
                viewModel: editViewModel,
                screenTitle: TranslateConstant.categoryEdit,
                initialCategoryTitle: title
            )
            
            ViewControllerSwitcher.shared.presentNavigationController(from: self, editVC)
        }
    }
    
    private func addCategoryButtonDidTap() {
        let newCategoryVC = NewCategoryViewController(viewModel: viewModel)
        ViewControllerSwitcher.shared.presentNavigationController(from: self, newCategoryVC)
    }
}

//MARK: - Data Source

extension CategoryViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.categoriesCount()
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CategoryCell.reuseIdentifier, for: indexPath) as? CategoryCell
        
        guard let cell else { return UITableViewCell() }
        
        cell.configure(with: viewModel.cellModel(at: indexPath.row))
        
        return cell
    }
}

//MARK: - Delegate

extension CategoryViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        tableViewCellHeight
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        viewModel.selectCategory(at: indexPath.row)
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let isLastRow = indexPath.row == viewModel.categoriesCount() - 1
        
        cell.separatorInset = isLastRow
        ? UIEdgeInsets(top: 0, left: 0, bottom: 0, right: .greatestFiniteMagnitude)
        : .zero
    }
    
    func tableView(_ tableView: UITableView,
                   contextMenuConfigurationForRowAt indexPath: IndexPath,
                   point: CGPoint) -> UIContextMenuConfiguration? {
        return UIContextMenuConfiguration(actionProvider: { [weak self] _ in
            let edit = UIAction(title: TranslateConstant.edit) { [weak self] _ in
                self?.viewModel.requestEditCategory(at: indexPath.row)
            }
            
            let showAlert = UIAction(title: TranslateConstant.delete,
                                     attributes: .destructive) { [weak self] _ in
                self?.confirmDeleteCategory(at: indexPath.row)
            }
            
            return UIMenu(title: "", children: [edit, showAlert])
        })
    }
    
    private func confirmDeleteCategory(at row: Int) {
        let deleteAlert = UIAlertController(title: TranslateConstant.categoryDeleteTrackerAlertTitle, message: nil, preferredStyle: .actionSheet)
        
        let deleteAction = UIAlertAction(title: TranslateConstant.delete, style: .destructive) { [weak self] _ in
            self?.viewModel.deleteCategory(at: row)
        }
        
        let cancelAction = UIAlertAction(title: TranslateConstant.cancel, style: .cancel)
        deleteAlert.addAction(deleteAction)
        deleteAlert.addAction(cancelAction)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            self?.present(deleteAlert, animated: true)
        }
    }
}

//MARK: - Layout

extension CategoryViewController {
    private func configView() {
        navigationItem.title = titleText
        view.backgroundColor = background
        
        configTableView()
        configButton()
    }
    
    
    private func configTableView() {
        categoriesTableView.separatorStyle = .none
        categoriesTableView.allowsSelection = true
        categoriesTableView.layer.cornerRadius = cornerRadius
        categoriesTableView.layer.masksToBounds = true
        
        categoriesTableView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(categoriesTableView)
        
        tableHeightConstraint = categoriesTableView.heightAnchor.constraint(equalToConstant: 0)
        tableHeightConstraint?.isActive = true
        
        NSLayoutConstraint.activate([
            categoriesTableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            categoriesTableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            categoriesTableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16)
        ])
        
        categoriesTableView.register(CategoryCell.self, forCellReuseIdentifier: CategoryCell.reuseIdentifier)
        categoriesTableView.delegate = self
        categoriesTableView.dataSource = self
    }
    
    private func configButton() {
        addCategoryButton.setTitle(buttonText, for: .normal)
        addCategoryButton.titleLabel?.font = buttonFont
        addCategoryButton.setTitleColor(buttonTextColor, for: .normal)
        addCategoryButton.backgroundColor = buttonBackground
        addCategoryButton.layer.cornerRadius = cornerRadius
        addCategoryButton.layer.masksToBounds = true
        
        addCategoryButton.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(addCategoryButton)
        
        NSLayoutConstraint.activate([
            addCategoryButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            addCategoryButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            addCategoryButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            addCategoryButton.heightAnchor.constraint(equalToConstant: buttonHeight)
        ])
        
        addCategoryButton.addAction(UIAction { [weak self] _ in
            self?.addCategoryButtonDidTap()
        }, for: .touchUpInside)
    }
}
