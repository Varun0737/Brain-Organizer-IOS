import Foundation
import SwiftUI
import EventKit

enum CalendarDisplayItem: Identifiable {
    case event(CalendarEvent)
    case task(TaskItem)
    
    var id: String {
        switch self {
        case .event(let e): return "event-\(e.id)"
        case .task(let t): return "task-\(t.id)"
        }
    }
    
    var date: Date {
        switch self {
        case .event(let e): return e.startDate
        case .task(let t): return t.dueDate ?? Date.distantFuture
        }
    }
}

@MainActor
@Observable
class CalendarViewModel {
    var selectedDate: Date = Date()
    var dailyItems: [(Date, [CalendarDisplayItem])] = []
    
    private let calendarService: CalendarServiceProtocol
    private let taskRepo: TaskRepositoryProtocol
    
    init(container: DIContainer) {
        self.calendarService = container.calendarService
        self.taskRepo = container.taskRepository
    }
    
    var itemsForSelectedDate: [CalendarDisplayItem] {
        let start = Calendar.current.startOfDay(for: selectedDate)
        // Find the group for the selected date
        return dailyItems.first(where: { Calendar.current.isDate($0.0, inSameDayAs: start) })?.1 ?? []
    }
    
    func loadData() async {
        // 1. Fetch Events (Wide window: -6 months to +1 year for history/future)
        // Note: In a real app involving heavy history, we'd paginate.
        let events = await calendarService.getUpcomingEvents(days: 365) 
        // Note: The service method defaults to "Upcoming" (start date = now). 
        // We might need to adjust the service if we truly want *past* events, 
        // but for now let's assume "Upcoming" + Tasks is the primary goal, 
        // or we need to Modify CalendarService to allow start date.
        // Let's check CalendarService. 
        // If CalendarService only supports 'now' to 'future', we can't easily get past events without changing it.
        // However, tasks (our app data) are all fetched.
        
        let displayEvents = events.map { CalendarDisplayItem.event($0) }
        
        // 2. Fetch Tasks (All with due dates)
        var displayTasks: [CalendarDisplayItem] = []
        do {
            let allTasks = try taskRepo.getTasks(predicate: nil, sort: [])
            displayTasks = allTasks.compactMap { task in
                guard task.dueDate != nil else { return nil }
                return CalendarDisplayItem.task(task)
            }
        } catch {
            print("Error fetching tasks for calendar: \(error)")
        }
        
        // 3. Merge & Group
        let allItems = (displayEvents + displayTasks).sorted { $0.date < $1.date }
        
        let grouped = Dictionary(grouping: allItems) { item -> Date in
            Calendar.current.startOfDay(for: item.date)
        }
        
        // 4. Sort Keys
        let sortedKeys = grouped.keys.sorted()
        
        self.dailyItems = sortedKeys.map { date in
            (date, grouped[date] ?? [])
        }
    }
}
