import Foundation
import SwiftData

@Model
final class Tag {
    var id: UUID
    var name: String
    var colorHex: String?
    
    // Inverse relationships if needed, but SwiftData handles many-to-many implicitly often.
    // Explicitly defining inverse can be helpful for queries.
    @Relationship(inverse: \TaskItem.tags)
    var tasks: [TaskItem]?
    
    @Relationship(inverse: \Note.tags)
    var notes: [Note]?
    
    init(name: String, colorHex: String? = nil) {
        self.id = UUID()
        self.name = name
        self.colorHex = colorHex
    }
}
