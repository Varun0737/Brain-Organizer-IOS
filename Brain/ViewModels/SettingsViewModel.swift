import Foundation
import SwiftUI

@MainActor
@Observable
class SettingsViewModel {
    var userProfile: UserProfile?
    
    private let repo: UserProfileRepositoryProtocol
    private let taskRepo: TaskRepositoryProtocol
    private let noteRepo: NoteRepositoryProtocol
    private let tagRepo: TagRepositoryProtocol
    
    init(container: DIContainer) {
        self.repo = container.userProfileRepository
        self.taskRepo = container.taskRepository
        self.noteRepo = container.noteRepository
        self.tagRepo = container.tagRepository
    }
    
    func loadProfile() {
        if let profile = try? repo.getUserProfile() {
            self.userProfile = profile
        } else {
            // Create default if missing
            let newProfile = UserProfile()
            try? repo.saveUserProfile(newProfile)
            self.userProfile = newProfile
        }
    }
    
    func updateProfile() {
        guard let profile = userProfile else { return }
        try? repo.saveUserProfile(profile)
    }
    
    func loadSampleData() {
        // Implement logic to wipe data and load generic sample data
        // For MVP, simplistic implementation:
        guard let profile = userProfile else { return }
        // ... (data generation logic)
        profile.showCalendarOnDashboard = true
        // Actually creating tasks/notes code would go here
    }
}
