import Foundation
import SwiftUI
import SwiftData

@MainActor
@Observable
class NoteListViewModel {
    var notes: [Note] = []
    var searchText: String = ""
    
    private let repo: NoteRepositoryProtocol
    
    init(container: DIContainer) {
        self.repo = container.noteRepository
    }
    
    func fetchNotes() {
        do {
            let allNotes = try repo.getNotes(predicate: nil, sort: [SortDescriptor(\Note.updatedAt, order: .reverse)])
            
            if searchText.isEmpty {
                self.notes = allNotes
            } else {
                self.notes = allNotes.filter {
                    $0.title.localizedCaseInsensitiveContains(searchText) ||
                    $0.body.localizedCaseInsensitiveContains(searchText)
                }
            }
        } catch {
            print("Error: \(error)")
        }
    }
    
    func togglePin(_ note: Note) {
        note.isPinned.toggle()
        try? repo.updateNote(note)
        fetchNotes()
    }
    
    func deleteNote(_ note: Note) {
        try? repo.deleteNote(note)
        fetchNotes()
    }
}
