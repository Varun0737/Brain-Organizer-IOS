import Foundation
import SwiftUI

@MainActor
@Observable
class OnboardingViewModel {
    var currentPage: Int = 0
    var isOnboardingComplete: Bool = false
    var isLoggedIn: Bool = false
    
    private let repo: UserProfileRepositoryProtocol
    
    init(container: DIContainer) {
        self.repo = container.userProfileRepository
        checkStatus()
    }
    
    func checkStatus() {
        if let profile = try? repo.getUserProfile() {
            self.isOnboardingComplete = profile.hasSeenOnboarding
            self.isLoggedIn = profile.isLoggedIn
        } else {
            self.isOnboardingComplete = false
            self.isLoggedIn = false
        }
    }
    
    func login(email: String, password: String) -> Bool {
        // Mock validation or check against stored profile
        // For MVP, if profile exists, check it. If not, fail (encourage register)
        if let profile = try? repo.getUserProfile() {
            if profile.email == email && profile.password == password {
                profile.isLoggedIn = true
                try? repo.saveUserProfile(profile)
                self.isLoggedIn = true
                return true
            }
        }
        return false
    }
    
    func register(email: String, password: String) {
        // Create new profile
        let profile = UserProfile(name: "User", email: email, isLoggedIn: true)
        profile.password = password
        try? repo.saveUserProfile(profile)
        self.isLoggedIn = true
        self.isOnboardingComplete = false // Reset onboarding for new user
    }
    
    func completeOnboarding() {
        if let profile = try? repo.getUserProfile() {
            profile.hasSeenOnboarding = true
            try? repo.saveUserProfile(profile)
        } else {
            let profile = UserProfile()
            profile.hasSeenOnboarding = true
            try? repo.saveUserProfile(profile)
        }
        self.isOnboardingComplete = true
    }
}
