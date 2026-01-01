import Foundation
import NaturalLanguage

enum CapturedContentType: String {
    case task
    case note
}

struct ClassificationResult {
    let type: CapturedContentType
    let extractedDate: Date?
    let extractedTags: [String]
}

protocol TextClassificationServiceProtocol {
    func classify(text: String) -> ClassificationResult
}

class TextClassificationService: TextClassificationServiceProtocol {
    
    func classify(text: String) -> ClassificationResult {
        let lowerText = text.lowercased()
        
        // Simple heuristic rules for MVP
        // In a real app, we would use an NLModel trained on labeled data.
        
        var type: CapturedContentType = .note
        var extractedDate: Date? = nil
        var extractedTags: [String] = []
        
        // Date detection
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue)
        let matches = detector?.matches(in: text, options: [], range: NSRange(location: 0, length: text.utf16.count))
        
        if let match = matches?.first, let date = match.date {
            extractedDate = date
            // If it has a date, it's likely a task
            type = .task
        }
        
        // Keyword detection for Task
        let taskKeywords = ["buy", "call", "do", "finish", "pay", "schedule", "remind", "todo"]
        let words = lowerText.components(separatedBy: .whitespacesAndNewlines)
        
        if type == .note { // Only check if not already determined by date
            for word in words {
                if taskKeywords.contains(word) {
                    type = .task
                    break
                }
            }
        }
        
        // Tag extraction (hashtags)
        let tagRegex = try? NSRegularExpression(pattern: "#(\\w+)", options: [])
        let tagMatches = tagRegex?.matches(in: text, options: [], range: NSRange(location: 0, length: text.utf16.count))
        
        tagMatches?.forEach { match in
            if let range = Range(match.range(at: 1), in: text) {
                extractedTags.append(String(text[range]))
            }
        }
        
        return ClassificationResult(type: type, extractedDate: extractedDate, extractedTags: extractedTags)
    }
}
