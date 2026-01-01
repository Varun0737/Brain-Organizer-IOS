import Foundation
import SwiftData

@MainActor
class TaskRepository: TaskRepositoryProtocol {
    private let context: ModelContext
    
    init(context: ModelContext) {
        self.context = context
    }
    
    func getTasks(predicate: Predicate<TaskItem>? = nil, sort: [SortDescriptor<TaskItem>] = []) throws -> [TaskItem] {
        let descriptor = FetchDescriptor<TaskItem>(predicate: predicate, sortBy: sort)
        return try context.fetch(descriptor)
    }
    
    func addTask(_ task: TaskItem) throws {
        context.insert(task)
        try context.save() // Auto-save for simplicity in MVP
    }
    
    func updateTask(_ task: TaskItem) throws {
        // SwiftData objects are observable and auto-save on context save usually
        try context.save()
    }
    
    func deleteTask(_ task: TaskItem) throws {
        context.delete(task)
        try context.save()
    }
}

@MainActor
class NoteRepository: NoteRepositoryProtocol {
    private let context: ModelContext
    
    init(context: ModelContext) {
        self.context = context
    }
    
    func getNotes(predicate: Predicate<Note>? = nil, sort: [SortDescriptor<Note>] = []) throws -> [Note] {
        let descriptor = FetchDescriptor<Note>(predicate: predicate, sortBy: sort)
        return try context.fetch(descriptor)
    }
    
    func addNote(_ note: Note) throws {
        context.insert(note)
        try context.save()
    }
    
    func updateNote(_ note: Note) throws {
        try context.save()
    }
    
    func deleteNote(_ note: Note) throws {
        context.delete(note)
        try context.save()
    }
}

@MainActor
class TagRepository: TagRepositoryProtocol {
    private let context: ModelContext
    
    init(context: ModelContext) {
        self.context = context
    }
    
    func getTags() throws -> [Tag] {
        return try context.fetch(FetchDescriptor<Tag>())
    }
    
    func addTag(_ tag: Tag) throws {
        context.insert(tag)
        try context.save()
    }
}

@MainActor
class UserProfileRepository: UserProfileRepositoryProtocol {
    private let context: ModelContext
    
    init(context: ModelContext) {
        self.context = context
    }
    
    func getUserProfile() throws -> UserProfile? {
        let descriptor = FetchDescriptor<UserProfile>()
        return try context.fetch(descriptor).first
    }
    
    func saveUserProfile(_ profile: UserProfile) throws {
        // Check if one exists?
        let existing = try getUserProfile()
        if existing == nil {
            context.insert(profile)
        }
        // If existing is not nil, and we passed a new object, likely logic error or just update fields.
        // For MVP, we assume we pass the same object or we handle it in VM.
        try context.save()
    }
}
