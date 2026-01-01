import SwiftUI

struct AppTheme {
    // Colors
    static let background = Color(UIColor.systemBackground)
    static let secondaryBackground = Color(UIColor.secondarySystemBackground)
    
    static let primaryAccent = Color.blue // User requested System Blue
    static let secondaryAccent = Color.teal // User requested System Teal/Mint
    
    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary
    
    static let separator = Color.gray.opacity(0.2)
    static let borderColor = Color.gray.opacity(0.3)
    
    // Layout
    static let cornerRadius: CGFloat = 16
    static let padding: CGFloat = 16
    
    // Shadows
    static let cardShadowRadius: CGFloat = 8
    static let cardShadowY: CGFloat = 4
    static let cardShadowOpacity: Double = 0.12
}

// Typography Extensions
extension Font {
    static let screenTitle = Font.largeTitle.weight(.bold)
    static let sectionHeader = Font.headline.weight(.semibold)
    static let cardTitle = Font.body.weight(.semibold)
    static let bodyContent = Font.body
    static let secondaryInfo = Font.caption.weight(.medium)
}

// Global View Modifiers
struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(AppTheme.padding)
            .background(AppTheme.secondaryBackground)
            .cornerRadius(AppTheme.cornerRadius)
            .shadow(color: Color.black.opacity(AppTheme.cardShadowOpacity), radius: AppTheme.cardShadowRadius, x: 0, y: AppTheme.cardShadowY)
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }
}

// Common Components

struct primaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(AppTheme.primaryAccent)
            .cornerRadius(AppTheme.cornerRadius) // Capsule or Rounded Rect, using consistent radius
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct FloatingCaptureButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 24, weight: .semibold)) // Standardize icon size
            .foregroundColor(.white)
            .frame(width: 60, height: 60)
            .background(AppTheme.primaryAccent)
            .clipShape(Circle())
            .shadow(color: AppTheme.primaryAccent.opacity(0.4), radius: 10, x: 0, y: 5)
            .scaleEffect(configuration.isPressed ? 0.90 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
