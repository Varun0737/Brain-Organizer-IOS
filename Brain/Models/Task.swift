import Foundation
import SwiftData

@Model
final class TaskItem {
    var id: UUID
    var title: String
    var details: String
    var createdAt: Date
    var updatedAt: Date
    var dueDate: Date?
    var isCompleted: Bool
    
    @Relationship(deleteRule: .nullify)
    var tags: [Tag]?
    
    init(title: String, details: String = "", dueDate: Date? = nil, tags: [Tag]? = []) {
        self.id = UUID()
        self.title = title
        self.details = details
        self.createdAt = Date()
        self.updatedAt = Date()
        self.dueDate = dueDate
        self.isCompleted = false
        self.tags = tags
    }
}
