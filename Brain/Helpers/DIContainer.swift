import Foundation
import Combine
import SwiftData

@MainActor
class DIContainer: ObservableObject {
    let taskRepository: TaskRepositoryProtocol
    let noteRepository: NoteRepositoryProtocol
    let tagRepository: TagRepositoryProtocol
    let userProfileRepository: UserProfileRepositoryProtocol
    
    let aiService: AIServiceProtocol
    let textClassificationService: TextClassificationServiceProtocol
    let calendarService: CalendarServiceProtocol
    let notificationService: NotificationServiceProtocol
    
    init(modelContext: ModelContext) {
        self.taskRepository = TaskRepository(context: modelContext)
        self.noteRepository = NoteRepository(context: modelContext)
        self.tagRepository = TagRepository(context: modelContext)
        self.userProfileRepository = UserProfileRepository(context: modelContext)
        
        self.aiService = MockAIService()
        self.textClassificationService = TextClassificationService()
        self.calendarService = CalendarService()
        self.notificationService = NotificationService()
    }
    
    // Preview helper
    static var preview: DIContainer {
        let container = BrainOSModelContainer.preview
        return DIContainer(modelContext: container.mainContext)
    }
}
