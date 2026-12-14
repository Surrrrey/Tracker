import UIKit

enum TrackerFilter: CaseIterable {
    case all
    case today
    case completed
    case incomplete

    var title: String {
        switch self {
        case .all: return TranslateConstant.filterAll
        case .today: return TranslateConstant.filterToday
        case .completed: return TranslateConstant.filterCompleted
        case .incomplete: return TranslateConstant.filterIncomplete
        }
    }

    var showsCheckmark: Bool {
        switch self {
        case .all, .today: return false
        case .completed, .incomplete: return true
        }
    }
}

final class TrackerFilterViewController: UIViewController {

    //MARK: - Layout Properties

    private let background = UIColor(resource: .whiteDay)
    private let cornerRadius = 16.0

    private let filtersTableView = UITableView(frame: .zero, style: .plain)
    private let tableViewCellHeight = 75.0

    //MARK: - Properties

    var currentFilter: TrackerFilter = .all
    var onFilterSelected: ((TrackerFilter) -> Void)?

    //MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        configView()
    }

    //MARK: - Private Methods

    private func configView() {
        navigationItem.title = TranslateConstant.filters
        view.backgroundColor = background

        configTableView()
    }

    private func configTableView() {
        filtersTableView.separatorStyle = .none
        filtersTableView.allowsSelection = true
        filtersTableView.layer.cornerRadius = cornerRadius
        filtersTableView.layer.masksToBounds = true
        filtersTableView.isScrollEnabled = false

        filtersTableView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(filtersTableView)

        NSLayoutConstraint.activate([
            filtersTableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            filtersTableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            filtersTableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            filtersTableView.heightAnchor.constraint(equalToConstant: tableViewCellHeight * Double(TrackerFilter.allCases.count))
        ])

        filtersTableView.register(FilterCell.self, forCellReuseIdentifier: FilterCell.reuseIdentifier)
        filtersTableView.delegate = self
        filtersTableView.dataSource = self
    }
}

//MARK: - Data Source

extension TrackerFilterViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        TrackerFilter.allCases.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: FilterCell.reuseIdentifier,
            for: indexPath
        ) as? FilterCell

        guard let cell else { return UITableViewCell() }

        let filter = TrackerFilter.allCases[indexPath.row]

        cell.configure(
            title: filter.title,
            isSelected: filter == currentFilter && filter.showsCheckmark,
            isLast: indexPath.row == TrackerFilter.allCases.count - 1
        )

        return cell
    }
}

//MARK: - Delegate

extension TrackerFilterViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        tableViewCellHeight
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        onFilterSelected?(TrackerFilter.allCases[indexPath.row])
        dismiss(animated: true)
    }

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let isLastRow = indexPath.row == TrackerFilter.allCases.count - 1

        cell.separatorInset = isLastRow
        ? UIEdgeInsets(top: 0, left: 0, bottom: 0, right: .greatestFiniteMagnitude)
        : .zero
    }
}
