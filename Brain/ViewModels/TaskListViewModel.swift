import Foundation
import SwiftUI
import SwiftData

@MainActor
@Observable
class TaskListViewModel {
    var tasks: [TaskItem] = []
    var filter: TaskFilter = .all
    var searchText: String = ""
    
    enum TaskFilter {
        case all, today, upcoming, completed
    }
    
    private let repo: TaskRepositoryProtocol
    
    init(container: DIContainer) {
        self.repo = container.taskRepository
    }
    
    func fetchTasks() {
        do {
            // Fetch all and filter in memory for MVP simplicity with complex SwiftData predicates
            let allTasks = try repo.getTasks(predicate: nil, sort: [SortDescriptor(\TaskItem.dueDate)])
            
            var filtered = allTasks
            
            // Filter by type
            switch filter {
            case .all:
                filtered = allTasks.filter { !$0.isCompleted }
            case .completed:
                filtered = allTasks.filter { $0.isCompleted }
            case .today:
                let today = Calendar.current.startOfDay(for: Date())
                let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
                filtered = allTasks.filter {
                    guard let d = $0.dueDate else { return false }
                    return d >= today && d < tomorrow && !$0.isCompleted
                }
            case .upcoming:
                let today = Calendar.current.startOfDay(for: Date())
                filtered = allTasks.filter {
                    guard let d = $0.dueDate else { return false }
                    return d >= today && !$0.isCompleted
                }
            }
            
            // Filter by search
            if !searchText.isEmpty {
                filtered = filtered.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
            }
            
            self.tasks = filtered
        } catch {
            print("Error: \(error)")
        }
    }
    
    func toggleComplete(_ task: TaskItem) {
        task.isCompleted.toggle()
        try? repo.updateTask(task)
        fetchTasks()
    }
    
    func deleteTask(_ task: TaskItem) {
        try? repo.deleteTask(task)
        fetchTasks()
    }
}
