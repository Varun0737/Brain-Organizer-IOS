import SwiftUI

struct DashboardView: View {
    @State var viewModel: DashboardViewModel
    @State private var showingAIAssistant = false
    @State private var showingCapture = false
    @State private var showingNewTask = false // Simplified: maps to capture for MVP
    
    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        
                        // 1. Header & Greeting
                        DashboardHeader(greeting: viewModel.greeting, userName: viewModel.userName)
                        
                        // 2. Quick Actions
                        QuickActionGrid(
                            onNewTask: { showingCapture = true },
                            onNewNote: { showingCapture = true }, // Reuse capture for MVP
                            onAskAI: { showingAIAssistant = true }
                        )
                        
                        // 3. Focus Section (Visibility of System Status)
                        if let focus = viewModel.focusItem {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Focus")
                                    .font(.sectionHeader)
                                    .padding(.horizontal)
                                
                                switch focus {
                                case .task(let task):
                                    FocusTaskCard(task: task, onComplete: {
                                        // Simple toggle for demo
                                        withAnimation {
                                            // Task toggle logic would go here ideally via VM
                                        }
                                    })
                                case .event(let event):
                                    FocusEventCard(event: event)

                                }
                            }
                        } else {
                            // All Caught Up State
                            AllCaughtUpCard()
                                .padding(.horizontal)
                        }
                        
                        // 4. Daily Snapshot (Clarity)
                        DailySnapshotCard(
                            tasksCount: viewModel.upcomingTasks.count + viewModel.overdueTasks.count,
                            eventsCount: viewModel.nextCalendarEvent != nil ? 1 : 0
                        )
                        .padding(.horizontal)
                        
                        // 5. Pinned/Recent (Recognition)
                        if !viewModel.pinnedNotes.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Pinned Notes")
                                    .font(.sectionHeader)
                                    .padding(.horizontal)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 16) {
                                        ForEach(viewModel.pinnedNotes) { note in
                                            NoteCard(note: note)
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                        }
                        
                        Spacer(minLength: 100)
                    }
                    .padding(.top)
                }
                .background(AppTheme.background.edgesIgnoringSafeArea(.all))
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingAIAssistant) {
                AIAssistantView()
            }
            .sheet(isPresented: $showingCapture) {
                // Assuming CaptureView exists and handles creation
                Text("Capture View Placeholder") // Replace with actual capture view in integration
            }
            .onAppear {
                Task { await viewModel.loadData() }
            }
        }
    }
}

// MARK: - Subcomponents

struct DashboardHeader: View {
    let greeting: String
    let userName: String
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting)
                    .font(.title2)
                    .foregroundColor(AppTheme.textSecondary)
                Text(userName)
                    .font(.screenTitle)
                    .foregroundColor(AppTheme.textPrimary)
            }
            Spacer()
            // Date Pill
            Text(Date().formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)))
                .font(.secondaryInfo)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(AppTheme.secondaryBackground)
                .clipShape(Capsule())
        }
        .padding(.horizontal)
    }
}

struct QuickActionGrid: View {
    let onNewTask: () -> Void
    let onNewNote: () -> Void
    let onAskAI: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            QuickActionButton(icon: "plus.circle.fill", label: "New Task", color: AppTheme.primaryAccent, action: onNewTask)
            QuickActionButton(icon: "note.text.badge.plus", label: "New Note", color: AppTheme.secondaryAccent, action: onNewNote)
            QuickActionButton(icon: "sparkles", label: "BrainOS", color: .purple, action: onAskAI)
        }
        .padding(.horizontal)
    }
}

struct QuickActionButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                Text(label)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(AppTheme.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 80)
            .background(AppTheme.secondaryBackground)
            .cornerRadius(16)
        }
    }
}

struct FocusTaskCard: View {
    let task: TaskItem
    let onComplete: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Button(action: onComplete) {
                Image(systemName: "circle")
                    .font(.title)
                    .foregroundColor(AppTheme.primaryAccent)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(task.title)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .lineLimit(2)
                
                HStack {
                    if let due = task.dueDate {
                        Label(due.formatted(date: .omitted, time: .shortened), systemImage: "clock")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                    Text("Top Priority")
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.orange.opacity(0.1))
                        .foregroundColor(.orange)
                        .cornerRadius(8)
                }
            }
            Spacer()
        }
        .padding()
        .background(AppTheme.secondaryBackground)
        .cornerRadius(AppTheme.cornerRadius)
        .padding(.horizontal)
    }
}

struct FocusEventCard: View {
    let event: CalendarEvent
    
    var body: some View {
        HStack(spacing: 16) {
            VStack {
                Text(event.startDate.formatted(.dateTime.month()))
                    .font(.caption)
                    .foregroundColor(.red)
                Text(event.startDate.formatted(.dateTime.day()))
                    .font(.title2)
                    .fontWeight(.bold)
            }
            .padding(12)
            .background(Color.red.opacity(0.1))
            .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.headline)
                Text(event.startDate.formatted(date: .omitted, time: .shortened) + " - " + event.endDate.formatted(date: .omitted, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
        }
        .padding()
        .background(AppTheme.secondaryBackground)
        .cornerRadius(AppTheme.cornerRadius)
        .padding(.horizontal)
    }
}

struct AllCaughtUpCard: View {
    var body: some View {
        HStack {
            Image(systemName: "checkmark.seal.fill")
                .foregroundColor(AppTheme.secondaryAccent)
                .font(.largeTitle)
            VStack(alignment: .leading) {
                Text("All Caught Up!")
                    .font(.headline)
                Text("No urgent tasks right now.")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
        }
        .padding()
        .background(AppTheme.secondaryBackground.opacity(0.5))
        .cornerRadius(AppTheme.cornerRadius)
    }
}

struct DailySnapshotCard: View {
    let tasksCount: Int
    let eventsCount: Int
    
    var body: some View {
        HStack(spacing: 20) {
            SnapshotItem(count: "\(tasksCount)", label: "Tasks Due", icon: "checklist")
            Rectangle().fill(Color.gray.opacity(0.2)).frame(width: 1, height: 40)
            SnapshotItem(count: "\(eventsCount)", label: "Events", icon: "calendar")
        }
        .padding()
        .background(AppTheme.secondaryBackground)
        .cornerRadius(AppTheme.cornerRadius)
    }
}

struct SnapshotItem: View {
    let count: String
    let label: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(AppTheme.primaryAccent)
                .frame(width: 40, height: 40)
                .background(AppTheme.primaryAccent.opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading) {
                Text(count)
                    .font(.title3)
                    .fontWeight(.bold)
                Text(label)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
        }
    }
}
