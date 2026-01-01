import SwiftUI

struct ContentView: View {
    @ObservedObject var diContainer: DIContainer
    @State private var onboardingVM: OnboardingViewModel
    @State private var showCaptureSheet = false
    
    // Inject VM
    init(diContainer: DIContainer) {
        self.diContainer = diContainer
        let vm = OnboardingViewModel(container: diContainer)
        _onboardingVM = State(initialValue: vm)
    }
    
    var body: some View {
        Group {
            if !onboardingVM.isLoggedIn {
                LoginView(viewModel: onboardingVM)
            } else if !onboardingVM.isOnboardingComplete {
                OnboardingView(viewModel: onboardingVM)
            } else {
                ZStack(alignment: .bottom) {
                    TabView {
                        DashboardView(viewModel: DashboardViewModel(container: diContainer))
                            .tabItem {
                                Label("Dashboard", systemImage: "square.grid.2x2")
                            }
                        
                        TaskListView(viewModel: TaskListViewModel(container: diContainer))
                            .tabItem {
                                Label("Tasks", systemImage: "checklist")
                            }
                        
                        NoteListView(viewModel: NoteListViewModel(container: diContainer))
                            .tabItem {
                                Label("Notes", systemImage: "note.text")
                            }
                            
                        // Calendar Tab
                        CalendarView(viewModel: CalendarViewModel(container: diContainer))
                            .tabItem {
                                Label("Calendar", systemImage: "calendar")
                            }
                        
                        SettingsView(viewModel: SettingsViewModel(container: diContainer))
                            .tabItem {
                                Label("Settings", systemImage: "gear")
                            }
                    }
                    .accentColor(AppTheme.primaryAccent)
                    
                    // Floating Capture Button
                    VStack {
                        Spacer()
                        Button(action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                showCaptureSheet = true
                            }
                        }) {
                            Image(systemName: "plus")
                        }
                        .buttonStyle(FloatingCaptureButtonStyle())
                        .padding(.bottom, 16) // Adjust to float above tab bar
                    }
                }
                .sheet(isPresented: $showCaptureSheet) {
                    CaptureView(viewModel: CaptureViewModel(container: diContainer))
                        .presentationDetents([.medium, .large])
                        .presentationDragIndicator(.visible)
                }
            }
        }
    }
}
