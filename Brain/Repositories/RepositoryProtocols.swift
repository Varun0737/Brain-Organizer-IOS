import Foundation
import SwiftData

protocol TaskRepositoryProtocol {
    func getTasks(predicate: Predicate<TaskItem>?, sort: [SortDescriptor<TaskItem>]) throws -> [TaskItem]
    func addTask(_ task: TaskItem) throws
    func updateTask(_ task: TaskItem) throws
    func deleteTask(_ task: TaskItem) throws
}

protocol NoteRepositoryProtocol {
    func getNotes(predicate: Predicate<Note>?, sort: [SortDescriptor<Note>]) throws -> [Note]
    func addNote(_ note: Note) throws
    func updateNote(_ note: Note) throws
    func deleteNote(_ note: Note) throws
}

protocol TagRepositoryProtocol {
    func getTags() throws -> [Tag]
    func addTag(_ tag: Tag) throws
}

protocol UserProfileRepositoryProtocol {
    func getUserProfile() throws -> UserProfile?
    func saveUserProfile(_ profile: UserProfile) throws
}
