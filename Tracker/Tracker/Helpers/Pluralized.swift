import Foundation

extension Int {
    var daysPluralized: String {
        String.localizedStringWithFormat(NSLocalizedString("days", comment: ""), self)
    }
}
