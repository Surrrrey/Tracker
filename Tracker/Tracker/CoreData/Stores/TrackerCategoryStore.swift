import CoreData

private enum CategoryStoreError: Error {
    case duplicateTitle
}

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
    
    func refresh() {
        refreshCache()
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
    
    func updateCategoryTitle(oldTitle: String, newTitle: String) throws {
        let trimmed = newTitle.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        if trimmed == oldTitle { return }

        if try categoryExists(withTitle: trimmed) {
            throw CategoryStoreError.duplicateTitle
        }

        let request = TrackerCategoryCD.fetchRequest()
        request.predicate = NSPredicate(format: "category == %@", oldTitle)
        request.fetchLimit = 1

        guard let entity = try context.fetch(request).first else { return }

        entity.category = trimmed
        try context.save()
    }
    
    func deleteCategory(title: String) throws {
        let request = TrackerCategoryCD.fetchRequest()
        request.predicate = NSPredicate(format: "category == %@", title)

        for entity in try context.fetch(request) {
            
            (entity.trackers?.allObjects ?? [])
                .compactMap { $0 as? TrackerCD }
                .forEach(context.delete)

            context.delete(entity)
        }

        try context.save()
    }
    
    private func categoryExists(withTitle title: String) throws -> Bool {
        let request = TrackerCategoryCD.fetchRequest()
        request.predicate = NSPredicate(format: "category == %@", title)
        request.fetchLimit = 1

        return try context.count(for: request) > 0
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
    
    func moveTracker(id: UUID, toCategoryTitle title: String) throws {
        let trackerRequest = TrackerCD.fetchRequest()
        trackerRequest.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        trackerRequest.fetchLimit = 1
        guard let tracker = try context.fetch(trackerRequest).first else { return }

        for category in try context.fetch(TrackerCategoryCD.fetchRequest()) {
            guard let current = category.trackers as? Set<TrackerCD>,
                  current.contains(tracker) else { continue }

            if category.category == title { return }

            var updated = current
            updated.remove(tracker)
            category.trackers = NSSet(set: updated)
        }

        let request = TrackerCategoryCD.fetchRequest()
        request.predicate = NSPredicate(format: "category == %@", title)
        request.fetchLimit = 1

        let target: TrackerCategoryCD
        if let existing = try context.fetch(request).first {
            target = existing
        } else {
            target = TrackerCategoryCD(context: context)
            target.category = title
        }

        var targetTrackers = (target.trackers as? Set<TrackerCD>) ?? []
        targetTrackers.insert(tracker)
        target.trackers = NSSet(set: targetTrackers)

        try context.save()
    }
}

extension TrackerCategoryStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<any NSFetchRequestResult>) {
        refreshCache()
        onCategoriesChanged?()
    }
}
