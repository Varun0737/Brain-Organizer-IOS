import Foundation

protocol AIServiceProtocol {
    func generateResponse(for query: String, context: String) async throws -> String
    func transcribeAudio() async throws -> String
}

class MockAIService: AIServiceProtocol {
    func generateResponse(for query: String, context: String) async throws -> String {
        // Find keywords in query to generate realistic mock responses
        let lowerQuery = query.lowercased()
        
        try? await Task.sleep(nanoseconds: 1 * 1_000_000_000) // Sleep 1 second
        
        if lowerQuery.contains("urgent") || lowerQuery.contains("important") {
            return "Based on your tasks, your most urgent items are 'Finish Report' due today and 'Buy Groceries' before the store closes."
        } else if lowerQuery.contains("summarize") {
            return "You have 5 notes about 'School'. The main themes are: Algebra homework, History project ideas, and the field trip schedule."
        } else if lowerQuery.contains("hello") || lowerQuery.contains("hi") {
            return "Hello! I'm BrainOS. How can I help you organize your day?"
        } else {
            return "That's an interesting question. Here is a summary of your recent activity: You've completed 3 tasks today and added 2 new notes. Keep up the good work!"
        }
    }
    
    func transcribeAudio() async throws -> String {
        try? await Task.sleep(nanoseconds: 2 * 1_000_000_000)
        return "Buy milk and call Mom tomorrow"
    }
}
