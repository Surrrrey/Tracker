import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        window = UIWindow(windowScene: windowScene)
        
        window?.rootViewController = makeRootVC()
        window?.makeKeyAndVisible()
    }

    func sceneDidDisconnect(_ scene: UIScene) {
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
    }

    func sceneWillResignActive(_ scene: UIScene) {
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
    }
    
    private func makeRootVC() -> UIViewController {
        let wasOnboardingPresented = UserDefaults.standard.bool(forKey: UserDefaultsKey.isOnboardingPresented)
        
        guard !wasOnboardingPresented else { return TabBarController() }
        
        let onBoardingVC = OnboardingViewController(transitionStyle: .scroll,
                                                    navigationOrientation: .horizontal)
        onBoardingVC.onFinish = { [weak self] in
            UserDefaults.standard.set(true, forKey: UserDefaultsKey.isOnboardingPresented)
            
            self?.switchToTabBar()
        }
        return onBoardingVC
    }
    
    private func switchToTabBar() {
        let tabBarController = TabBarController()
        
        guard let window else { return }
        
        UIView.transition(with: window,
                          duration: 0.3, animations: {
            window.rootViewController = tabBarController
        })
    }
}

