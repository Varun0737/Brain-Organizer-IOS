import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: UUID
    var name: String
    var email: String
    var password: String? // Plaintext for MVP demo only
    var isLoggedIn: Bool
    var hasSeenOnboarding: Bool
    var showCalendarOnDashboard: Bool
    var enableNotifications: Bool
    
    init(name: String = "User", email: String = "", isLoggedIn: Bool = false) {
        self.id = UUID()
        self.name = name
        self.email = email
        self.isLoggedIn = isLoggedIn
        self.hasSeenOnboarding = false
        self.showCalendarOnDashboard = true
        self.enableNotifications = true
    }
}
