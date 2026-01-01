import Foundation
import SwiftData

class BrainOSModelContainer {
    static let shared = BrainOSModelContainer()
    
    let container: ModelContainer
    
    init(inMemory: Bool = false) {
        let schema = Schema([
            TaskItem.self,
            Note.self,
            Tag.self,
            UserProfile.self
        ])
        
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        
        do {
            container = try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
    
    @MainActor
    static var preview: ModelContainer {
        let result = BrainOSModelContainer(inMemory: true)
        let context = result.container.mainContext
        
        // Add sample data for previews
        let workTag = Tag(name: "Work", colorHex: "#FF0000")
        let homeTag = Tag(name: "Home", colorHex: "#00FF00")
        context.insert(workTag)
        context.insert(homeTag)
        
        let task1 = TaskItem(title: "Buy Groceries", details: "Milk, Bread, Eggs", dueDate: Date(), tags: [homeTag])
        let task2 = TaskItem(title: "Finish Report", details: "Due EOD", dueDate: Date().addingTimeInterval(86400), tags: [workTag])
        context.insert(task1)
        context.insert(task2)
        
        let note1 = Note(title: "Meeting Notes", body: "Discussed Q4 goals...", isPinned: true, tags: [workTag])
        context.insert(note1)
        
        return result.container
    }
}
