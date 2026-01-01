import SwiftUI

struct SettingsView: View {
    @State var viewModel: SettingsViewModel
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Profile")) {
                    if let profile = viewModel.userProfile {
                        HStack {
                            Text("Name")
                            Spacer()
                            Text(profile.name)
                                .foregroundColor(.secondary)
                        }
                    } else {
                        Text("Loading profile...")
                    }
                }
                .listRowBackground(AppTheme.secondaryBackground)
                
                Section(header: Text("Data Management")) {
                    Button(action: {
                        viewModel.loadSampleData()
                    }) {
                        Text("Load Sample Data")
                            .foregroundColor(AppTheme.primaryAccent)
                    }
                }
                .listRowBackground(AppTheme.secondaryBackground)
                
                Section(header: Text("Development")) {
                   NavigationLink(destination: AIAssistantView()) {
                       Text("AI Assistant Debug")
                   }
                }
                .listRowBackground(AppTheme.secondaryBackground)
            }
            .navigationTitle("Settings")
            .background(AppTheme.background)
            .scrollContentBackground(.hidden) // Match custom theme
            .onAppear {
                viewModel.loadProfile()
            }
        }
    }
}
