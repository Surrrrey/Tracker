import Foundation

struct CategoryCellViewModel {
    let title: String
    let isSelected: Bool
    let isLast: Bool
}

final class CategoryViewModel {
    //MARK: - Bindings
    
    var onCategoriesUpdated: (() -> Void)?
    var onCategorySelected: ((TrackerCategory) -> Void)?
    
    var onCreateButtonStateChanged: ((Bool) -> Void)?
    var onCategoryCreated: (() -> Void)?
    
    //MARK: - Properties
    
    private let store: TrackerCategoryStore
    private var cellModels: [CategoryCellViewModel] = []
    private var currentCategoryTitle = ""
    private var selectedCategoryTitle: String?
    
    //MARK: - Init
    
    init(store: TrackerCategoryStore) {
        self.store = store
        subscribeOnStoreChanges()
    }
    
    //MARK: - Public Methods
    
    func fetchCategories() {
        try? store.performFetch()
    }
    
    func categoriesCount() -> Int {
        cellModels.count
    }
    
    func cellModel(at row: Int) -> CategoryCellViewModel {
        cellModels[row]
    }
    
    func selectCategory(at row: Int) {
        let category = store.categories[row]
        
        selectedCategoryTitle = category.category
        prepareCellModels()
        
        onCategorySelected?(category)
    }
    
    func preselectCategory(with title: String?) {
        selectedCategoryTitle = title
        prepareCellModels()
    }
    
    func categoryNameChanged(_ text: String) {
        currentCategoryTitle = text.trimmingCharacters(in: .whitespaces)
        onCreateButtonStateChanged?(!currentCategoryTitle.isEmpty)
    }
    
    func createCategory() {
        guard !currentCategoryTitle.isEmpty else { return }
        
        addCategory(with: currentCategoryTitle)
        onCategoryCreated?()
    }
    
    //MARK: - Private Methods
    
    private func addCategory(with title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        
        try? store.addNewTrackerCategory(TrackerCategory(category: trimmed, trackers: []))
    }
    
    private func subscribeOnStoreChanges() {
        store.onCategoriesChanged = { [weak self] in
            self?.prepareCellModels()
        }
    }
    
    private func prepareCellModels() {
        let count = store.categories.count
        
        cellModels = store.categories.enumerated().map( { index, category in
            CategoryCellViewModel(title: category.category,
                                  isSelected: category.category == selectedCategoryTitle,
                                  isLast: index == count - 1)
        })
        
        onCategoriesUpdated?()
    }
}
