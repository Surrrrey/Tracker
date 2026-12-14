import XCTest
import SnapshotTesting
@testable import Tracker

final class TrackerScreenshotTests: XCTestCase {

    func makeTabBarController() -> TabBarController {
        let trackersImage = UIImage(systemName: "record.circle.fill")
        let statisticImage = UIImage(systemName: "hare.fill")

        let tabBarController = TabBarController()
        let trackersVC = TrackersViewController()
        let statisticVC = StatisticViewController()

        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .whiteDay
        tabBarController.tabBar.standardAppearance = appearance
        tabBarController.tabBar.scrollEdgeAppearance = appearance
        tabBarController.tabBar.isTranslucent = false
        tabBarController.tabBar.backgroundColor = .whiteDay
        tabBarController.tabBar.tintColor = .ypBlue

        let navC = UINavigationController(rootViewController: trackersVC)
        navC.tabBarItem = UITabBarItem(title: TranslateConstant.trackers,
                                       image: trackersImage?.withTintColor(.ypGray).withRenderingMode(.alwaysOriginal),
                                       selectedImage: trackersImage)
        statisticVC.tabBarItem = UITabBarItem(title: TranslateConstant.statistic,
                                              image: statisticImage?.withTintColor(.ypGray).withRenderingMode(.alwaysOriginal),
                                              selectedImage: statisticImage)
        tabBarController.viewControllers = [navC, statisticVC]

        return tabBarController
    }

    func testLight() {
        assertSnapshot(of: makeTabBarController(), as: .image(traits: .init(userInterfaceStyle: .light)))
    }

    func testDark() {
        assertSnapshot(of: makeTabBarController(), as: .image(traits: .init(userInterfaceStyle: .dark)))
    }
}
