import UIKit

final class OnboardingViewController: UIPageViewController {
    
    private let label = UILabel()
    private let labelFirstText = TranslateConstant.onboardingFirstScreen
    private let labelSecondText = TranslateConstant.onboardingSecondScreen
    private let labelFont = UIFont.systemFont(ofSize: 32,weight: .bold)
    private let labelTextColor = UIColor(resource: .blackDay)
    
    private let button = UIButton()
    private let buttonBackgroundColor = UIColor(resource: .blackDay)
    private let buttonHeight = 60.0
    private let buttonCornerRadius = 16.0
    
    private let buttonText = TranslateConstant.onboardingButtonText
    private let buttonTextFont = UIFont.systemFont(ofSize: 16,weight: .medium)
    private let buttonTextColor = UIColor(resource: .whiteDay)
    
    var onFinish: (() -> Void)?
    
    lazy private var pages: [UIViewController] = {
        let firstVC = FirstViewController()
        
        let secondVC = SecondViewController()
        
        return [firstVC, secondVC]
    }()
    
    lazy private var pageControl: UIPageControl = {
        let pageControl = UIPageControl()
        pageControl.numberOfPages = pages.count
        pageControl.currentPage = 0
        
        pageControl.currentPageIndicatorTintColor = .blackDay
        pageControl.pageIndicatorTintColor = .blackDay.withAlphaComponent(0.3)
        
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        
        return pageControl
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        configPageController()
        
        configView()
    }
    
    private func buttonDidTap() {
        onFinish?()
    }
    
    private func configPageController() {
        dataSource = self
        delegate = self
        
        if let first = pages.first {
            setViewControllers([first], direction: .forward, animated: true, completion: nil)
        }
    }
    
    private func changeText(for index: Int) {
        let newText = index == 0 ? labelFirstText : labelSecondText
        
        guard label.text != newText else { return }
        
        UIView.transition(
            with: label,
            duration: 0.3,
            options: [.transitionCrossDissolve],
            animations: { self.label.text = newText }
        )

    }
}

extension OnboardingViewController: UIPageViewControllerDataSource {
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
        guard let viewControllerIndex = pages.firstIndex(of: viewController) else { return nil }
        
        let previousIndex = viewControllerIndex - 1
        
        guard previousIndex >= 0 else {
            return pages.last
        }
        
        return pages[previousIndex]
    }
    
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
        guard let VCIndex = pages.firstIndex(of: viewController) else { return nil }
        
        let nextIndex = VCIndex + 1
        
        guard nextIndex < pages.count else {
            return pages.first
        }
        
        return pages[nextIndex]
    }
}

//MARK: - Delegate

extension OnboardingViewController: UIPageViewControllerDelegate {
    func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
        if let currentVC = pageViewController.viewControllers?.first,
           let currentIndex = pages.firstIndex(of: currentVC) {
            pageControl.currentPage = currentIndex
            changeText(for: currentIndex)
        }
    }
}

//MARK: - Layout

extension OnboardingViewController {
    
    private func configView() {
        configButton()
        configPageControl()
        configLabel()
    }
    
    private func configButton() {
        button.setTitle(buttonText, for: .normal)
        button.titleLabel?.font = buttonTextFont
        button.tintColor = buttonTextColor
        button.backgroundColor = buttonBackgroundColor
        button.layer.cornerRadius = buttonCornerRadius
        button.layer.masksToBounds = true
        
        button.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(button)
        
        NSLayoutConstraint.activate([
            button.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            button.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
            button.heightAnchor.constraint(equalToConstant: buttonHeight)
        ])
        
        button.addAction(UIAction() { [weak self] _ in
            guard let self else { return }
            self.buttonDidTap()
        }, for: .touchUpInside)
    }
    
    private func configPageControl() {
        view.addSubview(pageControl)
        
        NSLayoutConstraint.activate([
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pageControl.bottomAnchor.constraint(equalTo: button.topAnchor, constant: -24)
        ])
    }
    
    private func configLabel() {
        label.numberOfLines = 2
        label.text = labelFirstText
        label.font = labelFont
        label.textColor = labelTextColor
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            label.bottomAnchor.constraint(equalTo: pageControl.topAnchor, constant: -130)
        ])
    }
}
