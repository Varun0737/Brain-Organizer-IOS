import Foundation
import SwiftUI
import SwiftData

@MainActor
@Observable
class DashboardViewModel {
    var greeting: String = "Good Morning"
    var upcomingTasks: [TaskItem] = []
    var overdueTasks: [TaskItem] = []
    var pinnedNotes: [Note] = []

    var nextCalendarEvent: CalendarEvent?
    var userName: String = "User"
    
    // UCD Focus
    var focusItem: FocusItem?
    
    enum FocusItem {
        case task(TaskItem)
        case event(CalendarEvent)
    }
    
    private let taskRepo: TaskRepositoryProtocol
    private let noteRepo: NoteRepositoryProtocol
    private let userRepo: UserProfileRepositoryProtocol
    private let calendarService: CalendarServiceProtocol
    
    init(container: DIContainer) {
        self.taskRepo = container.taskRepository
        self.noteRepo = container.noteRepository
        self.userRepo = container.userProfileRepository
        self.calendarService = container.calendarService
    }
    
    func loadData() async {
        updateGreeting()
        await fetchTasks()
        await fetchNotes()
        if let profile = try? userRepo.getUserProfile() {
            self.userName = profile.name
        }
        await fetchCalendar()
        determineFocus()
    }
    
    private func determineFocus() {
        // Simple UCD Logic:
        // 1. If EVENT is starting within 30 mins, show Event.
        // 2. Else if OVERDUE tasks exist, show oldest Overdue Task.
        // 3. Else if EVENT is today, show Next Event.
        // 4. Else show next Upcoming Task.
        
        let now = Date()
        
        // Check immediate event
        if let event = nextCalendarEvent, 
           event.startDate > now, 
           event.startDate.timeIntervalSince(now) < 1800 { // 30 mins
             self.focusItem = .event(event)
             return
        }
        
        if let firstOverdue = overdueTasks.first {
            self.focusItem = .task(firstOverdue)
            return
        }
        
        if let event = nextCalendarEvent {
            self.focusItem = .event(event)
            return
        }
        
        if let firstUpcoming = upcomingTasks.first {
            self.focusItem = .task(firstUpcoming)
            return
        }
        
        self.focusItem = nil
    }
    
    private func updateGreeting() {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { greeting = "Good Morning" }
        else if hour < 18 { greeting = "Good Afternoon" }
        else { greeting = "Good Evening" }
    }
    
    private func fetchTasks() async {
        // In real app, use predicates. For now fetch all and filter for simple logic usage if predicate too complex
        // Date/Overdue logic
        do {
            let allTasks = try taskRepo.getTasks(predicate: nil, sort: [])
            let now = Date()
            let todayStart = Calendar.current.startOfDay(for: now)
            let tomorrowStart = Calendar.current.date(byAdding: .day, value: 1, to: todayStart)!
            
            self.overdueTasks = allTasks.filter {
                guard let due = $0.dueDate else { return false }
                return due < now && !$0.isCompleted
            }
            
            self.upcomingTasks = allTasks.filter {
                guard let due = $0.dueDate else { return false }
                return due >= todayStart && due < tomorrowStart && !$0.isCompleted
            }
        } catch {
            print("Error fetching tasks: \(error)")
        }
    }
    
    private func fetchNotes() async {
        do {
            // Predicate for pinned
            let notes = try noteRepo.getNotes(predicate: nil, sort: [])
            self.pinnedNotes = notes.filter { $0.isPinned }
        } catch {
            print("Error fetching notes: \(error)")
        }
    }
    
    private func fetchCalendar() async {
        let events = await calendarService.getUpcomingEvents(days: 1)
        self.nextCalendarEvent = events.first
    }
}
