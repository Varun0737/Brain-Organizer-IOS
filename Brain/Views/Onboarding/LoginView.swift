import SwiftUI

struct LoginView: View {
    @Bindable var viewModel: OnboardingViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var isRegistering = false
    @State private var errorMessage = ""
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // Header
            VStack(spacing: 16) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 64))
                    .foregroundColor(AppTheme.primaryAccent)
                    .padding()
                    .background(Circle().fill(AppTheme.primaryAccent.opacity(0.1)))
                
                VStack(spacing: 4) {
                    Text("BrainOS")
                        .font(.screenTitle)
                        .foregroundColor(AppTheme.textPrimary)
                    
                    Text("Your smart daily life OS")
                        .font(.bodyContent)
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
            .padding(.bottom, 48)
            
            // Form
            VStack(spacing: 20) {
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: "envelope")
                            .foregroundColor(AppTheme.textSecondary)
                            .frame(width: 20)
                        TextField("Email", text: $email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                    }
                    .padding()
                    .background(AppTheme.secondaryBackground)
                    .cornerRadius(12)
                    
                    HStack {
                        Image(systemName: "lock")
                            .foregroundColor(AppTheme.textSecondary)
                            .frame(width: 20)
                        SecureField("Password", text: $password)
                            .textContentType(.password)
                    }
                    .padding()
                    .background(AppTheme.secondaryBackground)
                    .cornerRadius(12)
                }
                
                HStack {
                    Spacer()
                    Button("Forgot password?") {
                        // Action
                    }
                    .font(.caption)
                    .foregroundColor(AppTheme.primaryAccent)
                }
                
                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
            
            // Actions
            VStack(spacing: 16) {
                Button(action: handleAction) {
                    Text(isRegistering ? "Sign Up" : "Continue")
                }
                .buttonStyle(primaryButtonStyle())
                
                Button(action: { isRegistering.toggle(); errorMessage = "" }) {
                    Text(isRegistering ? "Already have an account? Log In" : "New here? Create Account")
                        .font(.bodyContent)
                        .foregroundColor(AppTheme.primaryAccent)
                }
                
                Button("Continue as Guest") {
                    // Guest logic could go here
                }
                .font(.bodyContent)
                .foregroundColor(AppTheme.textSecondary)
            }
            .padding(.horizontal, 24)
            
            Spacer()
            
            Text("By continuing you agree to the Terms & Privacy Policy.")
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .padding(.bottom, 16)
        }
        .background(AppTheme.background.edgesIgnoringSafeArea(.all))
    }
    
    func handleAction() {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill in all fields"
            return
        }
        
        if isRegistering {
            viewModel.register(email: email, password: password)
        } else {
            if !viewModel.login(email: email, password: password) {
                errorMessage = "Invalid credentials"
            }
        }
    }
}
