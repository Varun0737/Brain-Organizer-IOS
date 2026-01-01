import SwiftUI

struct AIAssistantView: View {
    @State private var query = ""
    @State private var responses: [ChatMessage] = [
        ChatMessage(text: "Hello! I am BrainOS. Ask me anything about your tasks or notes.", isUser: false)
    ]
    @State private var isThinking = false
    @Environment(\.dismiss) var dismiss
    
    let aiService = MockAIService()
    
    struct ChatMessage: Identifiable {
        let id = UUID()
        let text: String
        let isUser: Bool
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 4) {
                    Text("Ask BrainOS")
                        .font(.headline)
                    Text("Ask about your tasks and notes.")
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                }
                .padding()
                
                Divider()
                
                // Chat List
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(responses) { msg in
                                ChatBubble(message: msg)
                            }
                            if isThinking {
                                HStack {
                                    ProgressView()
                                        .padding()
                                        .background(AppTheme.secondaryBackground)
                                        .cornerRadius(16, corners: [.topLeft, .topRight, .bottomRight])
                                    Spacer()
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding()
                    }
                }
                
                Divider()
                
                // Input
                HStack {
                    TextField("Ask anything...", text: $query)
                        .padding(10)
                        .background(AppTheme.secondaryBackground)
                        .cornerRadius(20)
                    
                    Button(action: sendQuery) {
                        Image(systemName: "paperplane.fill")
                            .font(.title2)
                            .foregroundColor(query.isEmpty ? .gray : AppTheme.primaryAccent)
                    }
                    .disabled(query.isEmpty || isThinking)
                }
                .padding()
            }
            .background(AppTheme.background)
            .navigationBarHidden(true)
        }
    }
    
    func sendQuery() {
        let userMsg = ChatMessage(text: query, isUser: true)
        responses.append(userMsg)
        
        let currentQuery = query
        query = ""
        isThinking = true
        
        Task {
            do {
                // Mock delay
                let responseText = try await aiService.generateResponse(for: currentQuery, context: "")
                let aiMsg = ChatMessage(text: responseText, isUser: false)
                responses.append(aiMsg)
            } catch {
                responses.append(ChatMessage(text: "Error reaching AI.", isUser: false))
            }
            isThinking = false
        }
    }
}

struct ChatBubble: View {
    let message: AIAssistantView.ChatMessage
    
    var body: some View {
        HStack {
            if message.isUser { Spacer() }
            
            Text(message.text)
                .padding()
                .background(message.isUser ? AppTheme.primaryAccent : AppTheme.secondaryBackground)
                .foregroundColor(message.isUser ? .white : AppTheme.textPrimary)
                .cornerRadius(16)
            
            if !message.isUser { Spacer() }
        }
    }
}

// Helper for corner radius
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}
