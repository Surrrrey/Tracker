import UIKit

struct Tracker {
    let id: UUID
    let name: String
    let color: UIColor
    let emoji: String
    let schedule: Schedule
    let isPinned: Bool
    
    func isScheduled(on date: Date) -> Bool {
        switch schedule {
        case .none, .daily:
            return true
        case .weekly(let days):
            let current = Weekday.current(from: date)
            
            guard let current else { return false }
            
            return days.contains(current)            
        }
    }
}

extension Tracker {
    func withIsPinned(_ isPinned: Bool) -> Tracker {
        Tracker(id: id,
                name: name,
                color: color,
                emoji: emoji,
                schedule: schedule,
                isPinned: isPinned)
    }
}
