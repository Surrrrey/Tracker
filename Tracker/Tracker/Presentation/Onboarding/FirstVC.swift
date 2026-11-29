import UIKit

final class FirstViewController: UIViewController {
    let backgroundImage = UIImage(resource: .firstOnboardingScreen)
    let backgroundImageView = UIImageView()
        
    override func viewDidLoad() {
        super.viewDidLoad()
        
        configView()
    }
    
    private func configView() {
        configBackgroundImageView()
    }
    
    private func configBackgroundImageView() {
        backgroundImageView.image = backgroundImage
        backgroundImageView.contentMode = .center
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(backgroundImageView)
        
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}
