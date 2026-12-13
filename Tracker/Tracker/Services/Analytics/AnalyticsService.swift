import AppMetricaCore
import Foundation

final class AnalyticsService {
    static let shared = AnalyticsService()
    
    private init() {}
    
    static func activate() {
        guard let config = AppMetricaConfiguration(apiKey: "f81586ea-e14b-4831-88fb-44a0513a6c6a") else {
            print("AppMetrica configuration error: can't create configuration with apiKey")
            return }
        AppMetrica.activate(with: config)
    }
    
    func report(event name: String, params: [AnyHashable : Any]) {
        AppMetrica.reportEvent(name: name, parameters: params, onFailure: { error in
            print("AppMetrica report error:", error.localizedDescription)
        })
    }
}
