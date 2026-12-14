import UIKit

final class StatisticViewController: UIViewController {
    
    //MARK: - Layout Properties
    
    private let backgroundColor = UIColor(resource: .whiteDay)
    private let cornerRadius = 16.0
    
    private let titleLabel = UILabel()
    private let titleText = TranslateConstant.statistic
    private let titleFont = UIFont.systemFont(ofSize: 34, weight: .bold)
    private let titleTextColor = UIColor(resource: .blackDay)

    private let bestPeriodView = StatisticCardView()
    private let perfectDaysView = StatisticCardView()
    private let completedTrackersView = StatisticCardView()
    private let averageView = StatisticCardView()
    private let cardSpacing = 12.0
    private let cardHeight = 90.0

    private var emptyStatisticImageView = UIImageView()
    private let emptyStatisticImage = UIImage(resource: .dizzy)
    private let emptyStatisticSearchImage = UIImage(resource: .emptyTrackerSearch)
    private let emptyImageSize = CGSize(width: 80, height: 80)
    
    private let emptyStatisticLabel = UILabel()
    private let emptyStatisticLabelText = TranslateConstant.statisticEmpty
    private let emptyStatisticLabelFont = UIFont.systemFont(ofSize: 12, weight: .medium)
    private let emptyStatisticLabelTextColor = UIColor(resource: .blackDay)

    //MARK: - Properties
    
    private var categories: [TrackerCategory] = []
    private var completedTrackers: [TrackerRecord] = []

    private let categoryStore = TrackerCategoryStore()
    private let recordStore = TrackerRecordStore()
    private let statisticService = StatisticService()

    //MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        configViews()
        
        categoryStore.onCategoriesChanged = { [weak self] in self?.reloadContent() }
        recordStore.onRecordsChanged = { [weak self] in self?.reloadContent() }
        
        try? categoryStore.performFetch()
        try? recordStore.performFetch()

        reloadContent()
    }
    
    //MARK: - Public Methods
    
    //MARK: - Private Methods
    
    private func reloadContent() {
        categories = categoryStore.categories
        completedTrackers = recordStore.records

        let statistic = statisticService.calculate(
            records: completedTrackers,
            categories: categories
        )

        bestPeriodView.value = "\(statistic.bestPeriod)"
        perfectDaysView.value = "\(statistic.perfectDays)"
        completedTrackersView.value = "\(statistic.completedTrackers)"
        averageView.value = String(format: "%.1f", statistic.average)

        configureEmptyState(isEmpty: statistic.completedTrackers == 0)
    }
    
    private func configureEmptyState(isEmpty: Bool) {
        let cards = [bestPeriodView, perfectDaysView, completedTrackersView, averageView]

        if isEmpty {
            cards.forEach { $0.isHidden = true }

            if emptyStatisticImageView.superview == nil {
                emptyStatisticImageView.image = convertToBlack(image: UIImage(resource: .emptyStatistic))
                configEmptyImage()
                configEmptyLabel()
            }
        } else {
            cards.forEach { $0.isHidden = false }
            titleLabel.isHidden = false
            emptyStatisticImageView.removeFromSuperview()
            emptyStatisticLabel.removeFromSuperview()
        }
    }
}

//MARK: - Layout

extension StatisticViewController {
    
    private func configViews() {
        view.backgroundColor = backgroundColor
        
        configTitleLabel()
        configCards()
    }
    
    private func configTitleLabel() {
        titleLabel.text = titleText
        titleLabel.font = titleFont
        titleLabel.textColor = titleTextColor
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 44)
        ])
    }
    
    private func configCards() {
        [bestPeriodView, perfectDaysView, completedTrackersView, averageView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }

        NSLayoutConstraint.activate([
            bestPeriodView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 77),
            bestPeriodView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            bestPeriodView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),

            perfectDaysView.topAnchor.constraint(equalTo: bestPeriodView.bottomAnchor, constant: cardSpacing),
            perfectDaysView.leadingAnchor.constraint(equalTo: bestPeriodView.leadingAnchor),
            perfectDaysView.trailingAnchor.constraint(equalTo: bestPeriodView.trailingAnchor),

            completedTrackersView.topAnchor.constraint(equalTo: perfectDaysView.bottomAnchor, constant: cardSpacing),
            completedTrackersView.leadingAnchor.constraint(equalTo: bestPeriodView.leadingAnchor),
            completedTrackersView.trailingAnchor.constraint(equalTo: bestPeriodView.trailingAnchor),
            
            averageView.topAnchor.constraint(equalTo: completedTrackersView.bottomAnchor, constant: cardSpacing),
            averageView.leadingAnchor.constraint(equalTo: bestPeriodView.leadingAnchor),
            averageView.trailingAnchor.constraint(equalTo: bestPeriodView.trailingAnchor),

            bestPeriodView.heightAnchor.constraint(equalToConstant: cardHeight),
            perfectDaysView.heightAnchor.constraint(equalToConstant: cardHeight),
            completedTrackersView.heightAnchor.constraint(equalToConstant: cardHeight),
            averageView.heightAnchor.constraint(equalToConstant: cardHeight)
        ])

        bestPeriodView.title = TranslateConstant.bestPeriod
        perfectDaysView.title = TranslateConstant.perfectDays
        completedTrackersView.title = TranslateConstant.completedTrackers
        averageView.title = TranslateConstant.average
    }
    
    private func configEmptyImage() {
        emptyStatisticImageView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(emptyStatisticImageView)
        
        NSLayoutConstraint.activate([
            emptyStatisticImageView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            emptyStatisticImageView.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            emptyStatisticImageView.widthAnchor.constraint(equalToConstant: emptyImageSize.width),
            emptyStatisticImageView.heightAnchor.constraint(equalToConstant: emptyImageSize.height)
        ])
    }
    
    private func configEmptyLabel() {
        emptyStatisticLabel.text = emptyStatisticLabelText
        emptyStatisticLabel.font = emptyStatisticLabelFont
        emptyStatisticLabel.textColor = emptyStatisticLabelTextColor
        emptyStatisticLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(emptyStatisticLabel)
        
        NSLayoutConstraint.activate([
            emptyStatisticLabel.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            emptyStatisticLabel.topAnchor.constraint(equalTo: emptyStatisticImageView.bottomAnchor, constant: 8)
        ])
    }
    
    private func convertToBlack(image: UIImage) -> UIImage? {
        let blackImage = CIImage(image: image)?.applyingFilter("CIColorControls", parameters: [kCIInputSaturationKey: 0.0])
        guard let blackImage else { return nil }
        return UIImage(ciImage: blackImage)
    }
}
