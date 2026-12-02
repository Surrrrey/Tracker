import CoreData

final class TrackerCategoryStore: NSObject {
    private let context: NSManagedObjectContext
    
    var onCategoriesChanged: (() -> Void)?
    
    private(set) var categories: [TrackerCategory] = []
    
    private lazy var fetchedResultsController: NSFetchedResultsController<TrackerCategoryCD> = {
        let request = TrackerCategoryCD.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "category", ascending: true)]
        
        let frc = NSFetchedResultsController(fetchRequest: request,
                                             managedObjectContext: context,
                                             sectionNameKeyPath: nil,
                                             cacheName: nil)
        
        frc.delegate = self
        return frc
    }()
    
    override convenience init() {
        self.init(context: CoreDataStack.shared.context)
    }
    
    init(context: NSManagedObjectContext) {
        self.context = context
        super.init()
    }
    
    func performFetch() throws {
        try fetchedResultsController.performFetch()
        refreshCache()
        onCategoriesChanged?()
    }
    
    func addTrackers(_ trackers: [Tracker], toCategoryTitle title: String) throws {
        let request = TrackerCategoryCD.fetchRequest()
        request.predicate = NSPredicate(format: "category == %@", title)
        request.fetchLimit = 1
        
        let existingEntity = try context.fetch(request).first
        
        let currentTrackers = existingEntity.map {
            makeCategory(from: $0)?.trackers ?? []
        } ?? []
        
        let merged = TrackerCategory(category: title, trackers: currentTrackers + trackers)
        
        let entity = existingEntity ?? TrackerCategoryCD(context: context)
        try updateExistingTrackerCategory(entity, with: merged)
        
        try context.save()
    }
    
    func addNewTrackerCategory(_ trackerCategory: TrackerCategory) throws {
        try addTrackers(trackerCategory.trackers, toCategoryTitle: trackerCategory.category)
    }
    
    func updateExistingTrackerCategory(_ trackerCategoryCD: TrackerCategoryCD, with trackerCategory: TrackerCategory) throws {
        trackerCategoryCD.category = trackerCategory.category
        
        let ids: [UUID] = trackerCategory.trackers.map { $0.id }
        guard !ids.isEmpty else {
            trackerCategoryCD.trackers = nil
            return
        }
        let request = TrackerCD.fetchRequest()
        request.predicate = NSPredicate(format: "id IN %@", ids)
        
        let foundTrackers = try context.fetch(request)
        
        trackerCategoryCD.trackers = NSSet(array: foundTrackers)
    }
    
    private func refreshCache() {
        categories = (fetchedResultsController.fetchedObjects ?? []).compactMap {
            makeCategory(from: $0)
        }
    }
    
    private func makeCategory(from cd: TrackerCategoryCD) -> TrackerCategory? {
        guard let title = cd.category else { return nil }
        let trackers = (cd.trackers?.allObjects ?? [])
            .compactMap { $0 as? TrackerCD }
            .compactMap { $0.makeTracker() }
        return TrackerCategory(category: title, trackers: trackers)
    }
}

extension TrackerCategoryStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<any NSFetchRequestResult>) {
        refreshCache()
        onCategoriesChanged?()
    }
}
