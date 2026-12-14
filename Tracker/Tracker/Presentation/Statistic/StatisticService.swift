import Foundation

struct Statistic {
    let bestPeriod: Int
    let perfectDays: Int
    let completedTrackers: Int
    let average: Double
}

final class StatisticService {
    
    func calculate(records: [TrackerRecord],
                   categories: [TrackerCategory],
                   calendar: Calendar = .current) -> Statistic {
        let dayFormatter = { (date: Date) -> Date in
            calendar.startOfDay(for: date)
        }
        
        let completedDays = Set(records.map { dayFormatter($0.date) })
        let completed = records.count
        
        let bestPeriod = longestStreak(of: completedDays, calendar: calendar)
        
        let perfectDays = countPerfectDays(
            records: records,
            categories: categories,
            completedDays: completedDays,
            calendar: calendar
        )
        
        let average = completedDays.isEmpty
        ? 0.0
        : Double(completed) / Double(completedDays.count)
        
        return Statistic(bestPeriod: bestPeriod,
                         perfectDays: perfectDays,
                         completedTrackers: completed,
                         average: average)
    }
    
    private func longestStreak(of days: Set<Date>, calendar: Calendar) -> Int {
        guard !days.isEmpty else { return 0 }
        
        let sorted = days.sorted()
        var best = 1
        var current = 1
        
        for i in 1..<sorted.count {
            let gap = calendar.dateComponents([.day], from: sorted[i - 1], to: sorted[i]).day ?? 0
            current = gap == 1 ? current + 1 : 1
            best = max(best, current)
        }
        return best
    }
    
    private func countPerfectDays(records: [TrackerRecord],
                                  categories: [TrackerCategory],
                                  completedDays: Set<Date>,
                                  calendar: Calendar) -> Int {
        let allTrackers = categories.flatMap { $0.trackers }
        
        var result = 0
        
        for day in completedDays {
            let scheduled = allTrackers.filter { $0.isScheduled(on: day) }
            guard !scheduled.isEmpty else { continue }
            
            let done = Set(
                records
                    .filter { calendar.isDate($0.date, inSameDayAs: day) }
                    .map(\.trackerId)
            )
            
            if scheduled.allSatisfy({ done.contains($0.id) }) {
                result += 1
            }
        }
        
        return result
    }
}
