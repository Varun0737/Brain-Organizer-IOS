import SwiftUI

struct OnboardingView: View {
    @Bindable var viewModel: OnboardingViewModel
    
    var body: some View {
        TabView(selection: $viewModel.currentPage) {
            OnboardingPage(
                iconName: "doc.text.magnifyingglass",
                title: "Capture anything in a tap",
                description: "Ideas, tasks, notes—BrainOS turns them into something you’ll actually see again.",
                showNext: true,
                pageIndex: 0,
                viewModel: viewModel
            )
            .tag(0)
            
            OnboardingPage(
                iconName: "list.bullet.rectangle",
                title: "Clear daily overview",
                description: "Today’s tasks, pinned notes, and events in one clean dashboard.",
                showNext: true,
                pageIndex: 1,
                viewModel: viewModel
            )
            .tag(1)
            
            OnboardingPage(
                iconName: "sparkles",
                title: "A smart assistant for your day",
                description: "Let BrainOS summarize, plan, and prioritize for you.",
                showNext: false,
                pageIndex: 2,
                viewModel: viewModel
            )
            .tag(2)
        }
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
        .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
        .background(AppTheme.background.edgesIgnoringSafeArea(.all))
    }
}

struct OnboardingPage: View {
    let iconName: String
    let title: String
    let description: String
    let showNext: Bool
    let pageIndex: Int
    var viewModel: OnboardingViewModel
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: iconName)
                .font(.system(size: 80))
                .foregroundColor(AppTheme.primaryAccent)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(AppTheme.secondaryBackground)
                        .frame(width: 160, height: 160)
                )
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
            
            VStack(spacing: 12) {
                Text(title)
                    .font(.screenTitle)
                    .multilineTextAlignment(.center)
                    .foregroundColor(AppTheme.textPrimary)
                
                Text(description)
                    .font(.bodyContent)
                    .multilineTextAlignment(.center)
                    .foregroundColor(AppTheme.textSecondary)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
            
            if showNext {
                Button(action: {
                    withAnimation {
                        viewModel.currentPage += 1
                    }
                }) {
                    Text("Next")
                        .font(.headline)
                        .foregroundColor(AppTheme.primaryAccent)
                }
                .padding(.bottom, 50)
            } else {
                VStack(spacing: 16) {
                    Button(action: {
                        withAnimation {
                            viewModel.completeOnboarding()
                        }
                    }) {
                        Text("Get Started")
                    }
                    .buttonStyle(primaryButtonStyle())
                    
                    // Optional ghost button if desired
                    // Button("Sign In") { ... }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
        }
    }
}
