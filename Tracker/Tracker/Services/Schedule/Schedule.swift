import Foundation

enum Schedule {
    case none
    case daily
    case weekly(days: Set<Weekday>)
}

enum Weekday: Int, CaseIterable, Codable {
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday
    case sunday
    
    var calendarComponent: Calendar.Component {
        switch self {
        case .monday: return .weekday
        case .tuesday: return .weekday
        case .wednesday: return .weekday
        case .thursday: return .weekday
        case .friday: return .weekday
        case .saturday: return .weekday
        case .sunday: return .weekday
        }
    }
    
    var displayName: String {
        switch self {
        case .monday: return TranslateConstant.monday
        case .tuesday: return TranslateConstant.tuesday
        case .wednesday: return TranslateConstant.wednesday
        case .thursday: return TranslateConstant.thursday
        case .friday: return TranslateConstant.friday
        case .saturday: return TranslateConstant.saturday
        case .sunday: return TranslateConstant.sunday
        }
    }
    
    var displayShortName: String {
        switch self {
        case .monday: return TranslateConstant.mondayShort
        case .tuesday: return TranslateConstant.tuesdayShort
        case .wednesday: return TranslateConstant.wednesdayShort
        case .thursday: return TranslateConstant.thursdayShort
        case .friday: return TranslateConstant.fridayShort
        case .saturday: return TranslateConstant.saturdayShort
        case .sunday: return TranslateConstant.sundayShort
        }
    }
}

extension Weekday {
    static func current(from date: Date) -> Weekday? {
        let number = Calendar.current.component(.weekday, from: date)
        
        return Weekday(rawValue: (number + 5) % 7)
    }
}
