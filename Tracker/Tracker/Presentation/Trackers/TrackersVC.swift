import UIKit

final class TrackersViewController: UIViewController {
    
    //MARK: - Layout Properties
    
    private let backgroundColor = UIColor(resource: .whiteDay)
    
    private let addNewTaskButton = UIButton()
    private let newTaskButtonImage = UIImage(systemName: "plus")?.withTintColor(.blackDay)
    private let newTaskButtonSize = CGSize(width: 42, height: 42)
    
    private let datePicker = UIDatePicker()
    private let datePickerMode = UIDatePicker.Mode.date
    private let datePickerPreferredStyle = UIDatePickerStyle.compact
    private let datePickerBackgroundColor = UIColor(resource: .datePickerBackground) //Unused
    
    private let titleLabel = UILabel()
    private let titleText = TranslateConstant.trackers
    private let titleFont = UIFont.systemFont(ofSize: 34, weight: .bold)
    private let titleTextColor = UIColor(resource: .blackDay)

    private let searchField = UISearchTextField()
    private let searchFieldBackgroundColor = UIColor(resource: .searchFieldBackground)
    private let searchFieldPlaceholder = TranslateConstant.search
    private let searchFieldHeight = 36.0
    private let searchFieldFont = UIFont.systemFont(ofSize: 17, weight: .regular)
    
    private let trackersCollectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
    private let minimumInteritemSpacingForSection = 9.0
    private let cellHeight = 148.0
    private let collectionViewHeaderHeight = 34.0
    
    private var emptyTrackersImageView = UIImageView()
    private let emptyTrackersImage = UIImage(resource: .dizzy)
    private let emptyTrackersSearchImage = UIImage(resource: .emptyTrackerSearch)
    private let emptyImageSize = CGSize(width: 80, height: 80)
    
    private let emptyTrackersLabel = UILabel()
    private let emptyTrackersLabelText = TranslateConstant.emptyTrackers
    private let emptyTrackersSearchText = TranslateConstant.emptySearch
    private let emptyTrackersLabelFont = UIFont.systemFont(ofSize: 12, weight: .medium)
    private let emptyTrackersLabelTextColor = UIColor(resource: .blackDay)
    
    private let filterButton = UIButton(type: .system)
    private let filterButtonTitle = TranslateConstant.filters
    private let filterButtonCornerRadius = 16.0
    private let filterButtonHeight = 50.0
    private let filterButtonWidth = 114.0

    //MARK: - Properties
    
    private var currentFilter: TrackerFilter = .all

    private var categories: [TrackerCategory] = []
    
    private var completedTrackers: [TrackerRecord] = []
    
    private var currentDay = Date() {
        didSet {
            reloadContent()
        }
    }
    
    private var searchText: String = "" {
        didSet {
            reloadContent()
        }
    }
    
    private var sections: [(categoryTitle: String, trackers: [Tracker])] {
        var result: [(categoryTitle: String, trackers: [Tracker])] = []

        let pinned = categories
            .flatMap { $0.trackers }
            .filter { $0.isPinned && $0.isScheduled(on: currentDay) && matchesSearch($0) && matchesFilter($0) }

        if !pinned.isEmpty {
            result.append((categoryTitle: TranslateConstant.pinCategory, trackers: pinned))
        }

        result += categories.compactMap { category in
            let trackers = category.trackers
                .filter { !$0.isPinned && $0.isScheduled(on: currentDay) && matchesSearch($0) && matchesFilter($0) }

            return trackers.isEmpty
            ? nil
            : (categoryTitle: category.category, trackers: trackers)
        }

        return result
    }

    private var visibleTrackers: [Tracker] {
        categories
            .flatMap { $0.trackers }
            .filter { $0.isScheduled(on: currentDay) }
    }
    
    private let trackerStore = TrackerStore()
    private let categoryStore = TrackerCategoryStore()
    private let recordStore = TrackerRecordStore()
    
    private let analytics = AnalyticsService.shared
    
    //MARK: - Lifecycle
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        analytics.report(screen: "Main", event: "open")
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        analytics.report(screen: "Main", event: "close")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        configViews()
        
        trackerStore.onTrackersChanged = { [weak self] in
            self?.categoryStore.refresh()
            self?.reloadContent()}
        categoryStore.onCategoriesChanged = { [weak self] in self?.reloadContent()}
        recordStore.onRecordsChanged = { [weak self] in self?.reloadContent()}
        
        storesPerformFetch()
        
        addDatePikerTarget()
        reloadContent()
    }
    
    //MARK: - Private Methods
    
    private func storesPerformFetch() {
        try? trackerStore.performFetch()
        try? categoryStore.performFetch()
        try? recordStore.performFetch()
    }
    
    private func addNewTaskButtonDidTap() {
        let createdNewTrackerVC = CreatedNewTrackerVC()
        
        createdNewTrackerVC.onTrackerCreated = { [weak self] category in
            guard let self else { return }
            
            do {
                for tracker in category.trackers {
                    try self.trackerStore.addNewTracker(tracker)
                    analytics.report(screen: "Main", event: "click", item: "add_track")
                }
                try self.categoryStore.addTrackers(category.trackers, toCategoryTitle: category.category)
            } catch {
                print("Save failed:", error)
            }
        }
        
        ViewControllerSwitcher.shared.presentNavigationController(from: self, createdNewTrackerVC)
    }
    
    private func reloadContent() {
        categories = categoryStore.categories
        completedTrackers = recordStore.records
        
        let hasTrackersOnDay = categories.flatMap { $0.trackers }
            .contains { $0.isScheduled(on: currentDay) }
        filterButton.isHidden = !hasTrackersOnDay

        let isEmpty = sections.isEmpty
        
        if isEmpty {
            trackersCollectionView.isHidden = true

            let noTrackersAtAll = hasTrackersOnDay == false

            emptyTrackersLabel.text = noTrackersAtAll
            ? emptyTrackersLabelText
            : emptyTrackersSearchText

            emptyTrackersImageView.image = noTrackersAtAll
            ? convertToBlack(image: emptyTrackersImage)
            : convertToBlack(image: emptyTrackersSearchImage)

            if emptyTrackersImageView.superview == nil {
                configEmptyImage()
                configEmptyLabel()
            }
        } else {
            emptyTrackersImageView.removeFromSuperview()
            emptyTrackersLabel.removeFromSuperview()
            trackersCollectionView.isHidden = false
            trackersCollectionView.reloadData()
        }
    }
    
    private func isTrackerCompleted(_ tracker: Tracker) -> Bool {
        completedTrackers.contains { record in
            record.trackerId == tracker.id && Calendar.current.isDate(record.date, inSameDayAs: currentDay)
        }
    }
    
    private func isFutureDaySelected() -> Bool {
        Calendar.current.startOfDay(for: currentDay) >
        Calendar.current.startOfDay(for: Date())
    }
    
    private func trackerCompletedButtonDidTap(for tracker: Tracker) {
        guard !isFutureDaySelected() else { return } // TODO: - Можно показать ошибку с информацией о том что выбран день из будущего либо изменить фон кнопки на неактивный
        
        analytics.report(screen: "Main", event: "click", item: "track")
        
        if let index = completedTrackers.firstIndex(where: {
            $0.trackerId == tracker.id &&
            Calendar.current.isDate($0.date, inSameDayAs: currentDay)
        }) {
            try? recordStore.deleteTrackerRecord(completedTrackers[index])

        } else {
            try? recordStore.addNewTrackerRecord(TrackerRecord(trackerId: tracker.id, date: currentDay))
        }
        trackersCollectionView.reloadData()
    }
    
    private func addDatePikerTarget() {
        datePicker.addTarget(self, action: #selector(datePickerValueChanged(_:)), for: .valueChanged)
    }
    
    @objc private func datePickerValueChanged(_ sender: UIDatePicker) {
        currentDay = Calendar.current.startOfDay(for: sender.date)
    }
    
    @objc private func searchTextChanged() {
        searchText = searchField.text ?? ""
    }
    
    private func togglePin(for tracker: Tracker) {
        do {
            try trackerStore.updateTracker(tracker.withIsPinned(!tracker.isPinned))
        } catch {
            print("Pin toggle failed:", error)
        }
    }
    
    private func confirmDelete(tracker: Tracker) {
        let alert = UIAlertController(title: TranslateConstant.deleteTrackerAlertTitle,
                                      message: nil,
                                      preferredStyle: .actionSheet)

        alert.addAction(UIAlertAction(title: TranslateConstant.delete, style: .destructive) { [weak self] _ in
            self?.deleteTracker(tracker)
        })
        alert.addAction(UIAlertAction(title: TranslateConstant.cancel, style: .cancel))

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            self?.present(alert, animated: true)
        }
    }

    private func deleteTracker(_ tracker: Tracker) {
        try? trackerStore.deleteTracker(tracker)
    }
    
    private func presentEditTracker(for tracker: Tracker) {
        let categoryTitle = categories.first { $0.trackers.contains { $0.id == tracker.id } }?.category
        
        let completedDays = Set(
            completedTrackers
                .filter { $0.trackerId == tracker.id }
                .map { Calendar.current.startOfDay(for: $0.date) }
        ).count

        let editVC = CreatedNewTrackerVC(editingTracker: tracker, categoryTitle: categoryTitle, completedDays: completedDays)

        editVC.onTrackerUpdated = { [weak self] updated in
            guard let self else { return }

            do {
                try self.trackerStore.updateTracker(updated)

                if let newTitle = editVC.pickedCategory?.category,
                   let oldTitle = categoryTitle,
                   oldTitle != newTitle {
                    try self.categoryStore.moveTracker(id: updated.id, toCategoryTitle: newTitle)
                }
            } catch {
                print("Update failed:", error)
            }
        }

        ViewControllerSwitcher.shared.presentNavigationController(from: self, editVC)
    }
    
    private func matchesSearch(_ tracker: Tracker) -> Bool {
        guard !searchText.isEmpty else { return true }
        return tracker.name.localizedCaseInsensitiveContains(searchText)
    }
    
    private func matchesFilter(_ tracker: Tracker) -> Bool {
        switch currentFilter {
        case .all, .today:
            return true
        case .completed:
            return isTrackerCompleted(tracker)
        case .incomplete:
            return !isTrackerCompleted(tracker)
        }
    }
    
    private func presentFilters() {
        let filterVC = TrackerFilterViewController()
        filterVC.currentFilter = currentFilter
        filterVC.onFilterSelected = { [weak self] filter in
            self?.applyFilter(filter)
        }
        
        analytics.report(screen: "Main", event: "click", item: "filter")
        ViewControllerSwitcher.shared.presentNavigationController(from: self, filterVC)
    }

    private func applyFilter(_ filter: TrackerFilter) {
        switch filter {
        case .all:
            currentFilter = .all
        case .today:
            currentFilter = .all
            let today = Calendar.current.startOfDay(for: Date())
            datePicker.setDate(today, animated: true)
            currentDay = today
        case .completed, .incomplete:
            currentFilter = filter
        }

        reloadContent()
    }
}

//MARK: - Data Source

extension TrackersViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        sections.count
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        sections[section].trackers.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: TrackerCell.reuseIdentifier, for: indexPath) as? TrackerCell

        guard let cell else { return UICollectionViewCell(frame: .zero)}
        
        let tracker = sections[indexPath.section].trackers[indexPath.item]

        cell.tracker = tracker
        cell.isCompleted = isTrackerCompleted(tracker)
        cell.completedDays = Set(
            completedTrackers.filter { $0.trackerId == tracker.id }
                .map { Calendar.current.startOfDay(for: $0.date) }).count
        
        if isFutureDaySelected() {
            cell.isCompleted = false
            cell.isUserInteractionEnabled = false
        } else {
            cell.isUserInteractionEnabled = true
        }
        
        cell.onToggle = { [weak self] in
            self?.trackerCompletedButtonDidTap(for: tracker)
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        var id: String
        switch kind {
    case UICollectionView.elementKindSectionHeader:
        id = SupplementaryView.reuseIdentifier
        case UICollectionView.elementKindSectionFooter:
        id = ""
        default :
        id = ""
    }
    
    let view = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: id, for: indexPath) as? SupplementaryView
    
    guard let view else {
        print("Failed to supply a supplementary view")
        return UICollectionReusableView()}
    
        view.titleLabel.text = sections[indexPath.section].categoryTitle
    
    return view
    }
}

//MARK: - Delegate Flow

extension TrackersViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: collectionView.bounds.width / 2 - (minimumInteritemSpacingForSection / 2), height: cellHeight)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        minimumInteritemSpacingForSection
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        UIEdgeInsets(top: 12, left: 0, bottom: 16, right: 0)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        CGSize(width: collectionView.frame.width, height: collectionViewHeaderHeight)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        contextMenuConfigurationForItemAt indexPath: IndexPath,
                        point: CGPoint) -> UIContextMenuConfiguration? {

        let tracker = sections[indexPath.section].trackers[indexPath.item]

        return UIContextMenuConfiguration(actionProvider: { [weak self] _ in
            let edit = UIAction(title: TranslateConstant.edit) { [weak self] _ in
                self?.analytics.report(screen: "Main", event: "click", item: "edit")
                self?.presentEditTracker(for: tracker)
            }

            let pin = UIAction(title: tracker.isPinned ? TranslateConstant.unpin : TranslateConstant.pin) { [weak self] _ in
                self?.analytics.report(screen: "Main", event: "click", item: "delete")
                self?.togglePin(for: tracker)
            }

            let delete = UIAction(title: TranslateConstant.delete,
                                  attributes: .destructive) { [weak self] _ in
                self?.confirmDelete(tracker: tracker)
            }

            return UIMenu(title: "", children: [pin, edit, delete])
        })
    }
}

//MARK: - Layout

extension TrackersViewController {
    
    private func configViews() {
        view.backgroundColor = backgroundColor
        
        configNavigationBar()
        configTitleLabel()
        configSearchField()
        configCollectionView()
    }
    
    private func configNavigationBar() {
        configDatePicker()
        configAddNewTaskButton()
        
        navigationController?.isNavigationBarHidden = false
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: datePicker)
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: addNewTaskButton)
        
        if #available(iOS 26.0, *) {
            navigationItem.leftBarButtonItem?.hidesSharedBackground = true
            navigationItem.rightBarButtonItem?.hidesSharedBackground = true
        }
    }
    
    private func configAddNewTaskButton() {
        addNewTaskButton.setImage(newTaskButtonImage, for: .normal)
        addNewTaskButton.tintColor = .blackDay
        
        addNewTaskButton.addAction(UIAction { [weak self] _ in
            self?.addNewTaskButtonDidTap()
        }, for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            addNewTaskButton.widthAnchor.constraint(equalToConstant: newTaskButtonSize.width),
            addNewTaskButton.heightAnchor.constraint(equalToConstant: newTaskButtonSize.height)
        ])
    }
    
    private func configDatePicker() {
        datePicker.datePickerMode = datePickerMode
        datePicker.preferredDatePickerStyle = datePickerPreferredStyle
        
        datePicker.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            datePicker.widthAnchor.constraint(equalToConstant: 100)
        ])
    }
    
    private func configTitleLabel() {
        titleLabel.text = titleText
        titleLabel.font = titleFont
        titleLabel.textColor = titleTextColor
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 1)
        ])
    }
    
    private func configSearchField() {
        searchField.font = searchFieldFont
        searchField.placeholder = searchFieldPlaceholder
        searchField.textColor = .blackDay
        searchField.leftView?.tintColor = .ypGray
        searchField.tintColor = .ypGray
        searchField.backgroundColor = searchFieldBackgroundColor
        
        searchField.addTarget(self, action: #selector(searchTextChanged), for: .editingChanged)
        
        searchField.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(searchField)
        
        NSLayoutConstraint.activate([
            searchField.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            searchField.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            searchField.heightAnchor.constraint(equalToConstant: searchFieldHeight),
            searchField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 7)
        ])
    }
    
    private func configCollectionView() {
        setDelegate()
        setDataSource()
        registerCell()
        registerHeader()
        trackersCollectionView.backgroundColor = .clear
        
        trackersCollectionView.allowsMultipleSelection = false
        
        trackersCollectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 100, right: 0)

        trackersCollectionView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(trackersCollectionView)

        NSLayoutConstraint.activate([
            trackersCollectionView.topAnchor.constraint(equalTo: searchField.bottomAnchor, constant: 34),
            trackersCollectionView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            trackersCollectionView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            trackersCollectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: 0)
        ])
        configFilterButton()
    }
    
    private func setDelegate() {
        trackersCollectionView.delegate = self
    }
    
    private func setDataSource() {
        trackersCollectionView.dataSource = self
    }
    
    private func registerCell() {
        trackersCollectionView.register(TrackerCell.self, forCellWithReuseIdentifier: TrackerCell.reuseIdentifier)
    }
    
    private func registerHeader() {
        trackersCollectionView.register(SupplementaryView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: SupplementaryView.reuseIdentifier)
    }
    
    private func configEmptyImage() {
        emptyTrackersImageView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(emptyTrackersImageView)
        
        NSLayoutConstraint.activate([
            emptyTrackersImageView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            emptyTrackersImageView.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            emptyTrackersImageView.widthAnchor.constraint(equalToConstant: emptyImageSize.width),
            emptyTrackersImageView.heightAnchor.constraint(equalToConstant: emptyImageSize.height)
        ])
    }
    
    private func configEmptyLabel() {
        emptyTrackersLabel.font = emptyTrackersLabelFont
        emptyTrackersLabel.textColor = emptyTrackersLabelTextColor
        emptyTrackersLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(emptyTrackersLabel)
        
        NSLayoutConstraint.activate([
            emptyTrackersLabel.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            emptyTrackersLabel.topAnchor.constraint(equalTo: emptyTrackersImageView.bottomAnchor, constant: 8)
        ])
    }
    
    private func configFilterButton() {
        filterButton.setTitle(filterButtonTitle, for: .normal)
        filterButton.setTitleColor(.whiteDay, for: .normal)
        filterButton.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        filterButton.backgroundColor = .ypBlue
        filterButton.layer.cornerRadius = filterButtonCornerRadius
        filterButton.isHidden = true

        filterButton.addAction(UIAction { [weak self] _ in
            self?.presentFilters()
        }, for: .touchUpInside)

        filterButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(filterButton)

        NSLayoutConstraint.activate([
            filterButton.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            filterButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            filterButton.heightAnchor.constraint(equalToConstant: filterButtonHeight),
            filterButton.widthAnchor.constraint(equalToConstant: filterButtonWidth)
        ])
    }
    
    private func convertToBlack(image: UIImage) -> UIImage? {
        let blackImage = CIImage(image: image)?.applyingFilter("CIColorControls", parameters: [kCIInputSaturationKey: 0.0])
        guard let blackImage else { return nil }
        return UIImage(ciImage: blackImage)
    }
}
