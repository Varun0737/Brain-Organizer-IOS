import XCTest
import SwiftData
@testable import Brain

final class BrainOSTests: XCTestCase {
    var container: ModelContainer!
    var context: ModelContext!
    var taskRepo: TaskRepository!
    
    @MainActor
    override func setUpWithError() throws {
        // Use in-memory container
        let schema = Schema([TaskItem.self, Note.self, Tag.self, UserProfile.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        container = try ModelContainer(for: schema, configurations: [config])
        context = container.mainContext
        taskRepo = TaskRepository(context: context)
    }
    
    @MainActor
    func testTaskCreation() throws {
        let task = TaskItem(title: "Test Task", details: "Detail")
        try taskRepo.addTask(task)
        
        let fetched = try taskRepo.getTasks()
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.title, "Test Task")
        XCTAssertFalse(fetched.first?.isCompleted ?? true)
    }
    
    @MainActor
    func testOverdueLogic() throws {
        let pastDate = Date().addingTimeInterval(-3600) // 1 hour ago
        let task = TaskItem(title: "Overdue Task", dueDate: pastDate)
        
        XCTAssertTrue(task.dueDate?.isOverdue ?? false)
        
        let futureDate = Date().addingTimeInterval(3600)
        let futureTask = TaskItem(title: "Future Task", dueDate: futureDate)
        
        XCTAssertFalse(futureTask.dueDate?.isOverdue ?? true)
    }
    
    func testTextClassification() {
        let service = TextClassificationService()
        
        let taskText = "Buy milk tomorrow"
        let taskResult = service.classify(text: taskText)
        XCTAssertEqual(taskResult.type, .task, "Should classify 'Buy milk tomorrow' as task")
        
        let noteText = "Journal about my feelings"
        let noteResult = service.classify(text: noteText)
        XCTAssertEqual(noteResult.type, .note, "Should classify generic text as note")
        
        // Tags
        let tagText = "Project ideas #work #urgent"
        let tagResult = service.classify(text: tagText)
        XCTAssertTrue(tagResult.extractedTags.contains("#work"))
        XCTAssertTrue(tagResult.extractedTags.contains("#urgent"))
    }
    
    @MainActor
    func testTaskFilter() throws {
        let task1 = TaskItem(title: "Done", details: "")
        task1.isCompleted = true
        let task2 = TaskItem(title: "Not Done", details: "")
        
        try taskRepo.addTask(task1)
        try taskRepo.addTask(task2)
        
        let all = try taskRepo.getTasks()
        let completed = all.filter { $0.isCompleted }
        let active = all.filter { !$0.isCompleted }
        
        XCTAssertEqual(completed.count, 1)
        XCTAssertEqual(active.count, 1)
        XCTAssertEqual(active.first?.title, "Not Done")
    }
}
