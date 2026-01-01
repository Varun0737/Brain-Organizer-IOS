import Foundation
import SwiftData

@Model
final class Note {
    var id: UUID
    var title: String
    var body: String
    var createdAt: Date
    var updatedAt: Date
    var isPinned: Bool
    
    @Relationship(deleteRule: .nullify)
    var tags: [Tag]?
    
    init(title: String, body: String = "", isPinned: Bool = false, tags: [Tag]? = []) {
        self.id = UUID()
        self.title = title
        self.body = body
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isPinned = isPinned
        self.tags = tags
    }
}
