import Foundation
import SwiftUI

@MainActor
@Observable
class CaptureViewModel {
    var inputText: String = ""
    var isRecording: Bool = false
    
    // Analysis results
    var detectedType: CapturedContentType = .note
    var detectedDate: Date?
    var detectedTags: [String] = []
    
    private let classificationService: TextClassificationServiceProtocol
    private let aiService: AIServiceProtocol
    private let taskRepo: TaskRepositoryProtocol
    private let noteRepo: NoteRepositoryProtocol
    private let tagRepo: TagRepositoryProtocol
    
    init(container: DIContainer) {
        self.classificationService = container.textClassificationService
        self.aiService = container.aiService
        self.taskRepo = container.taskRepository
        self.noteRepo = container.noteRepository
        self.tagRepo = container.tagRepository
    }
    
    func analyzeText() {
        let result = classificationService.classify(text: inputText)
        self.detectedType = result.type
        self.detectedDate = result.extractedDate
        self.detectedTags = result.extractedTags
    }
    
    func saveItem() async {
        do {
            // Resolve tags
            var finalTags: [Tag] = []
            let existingTags = try tagRepo.getTags()
            
            for tagName in detectedTags {
                if let existing = existingTags.first(where: { $0.name.lowercased() == tagName.lowercased() }) {
                    finalTags.append(existing)
                } else {
                    let newTag = Tag(name: tagName)
                    try tagRepo.addTag(newTag)
                    finalTags.append(newTag)
                }
            }
            
            if detectedType == .task {
                let task = TaskItem(title: inputText, details: "", dueDate: detectedDate, tags: finalTags)
                try taskRepo.addTask(task)
            } else {
                let note = Note(title: inputText, body: "", isPinned: false, tags: finalTags)
                try noteRepo.addNote(note)
            }
            
            // Clear input
            inputText = ""
            detectedDate = nil
            detectedTags = []
        } catch {
            print("Error saving item: \(error)")
        }
    }
    
    func toggleRecording() async {
        isRecording.toggle()
        if !isRecording {
            // Stop recording logic would go here
            // Mock transcription
            if let text = try? await aiService.transcribeAudio() {
                self.inputText = text
                analyzeText()
            }
        }
    }
}
