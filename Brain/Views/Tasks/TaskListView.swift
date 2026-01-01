import SwiftUI

struct TaskListView: View {
    @State var viewModel: TaskListViewModel
    @State private var showingDetail = false
    @State private var selectedTask: TaskItem?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header + Segment
                VStack(spacing: 16) {
                    Picker("Filter", selection: $viewModel.filter) {
                        Text("Today").tag(TaskListViewModel.TaskFilter.today)
                        Text("Upcoming").tag(TaskListViewModel.TaskFilter.upcoming)
                        Text("All").tag(TaskListViewModel.TaskFilter.all)
                        Text("Done").tag(TaskListViewModel.TaskFilter.completed)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                    
                    // Custom Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        TextField("Search tasks...", text: $viewModel.searchText)
                    }
                    .padding(10)
                    .background(AppTheme.secondaryBackground)
                    .cornerRadius(10)
                    .padding(.horizontal)
                }
                .padding(.bottom)
                .background(AppTheme.background)
                
                // Task List
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.tasks) { task in
                            NewTaskRow(task: task) {
                                withAnimation {
                                    viewModel.toggleComplete(task)
                                }
                            }
                            .padding(.horizontal)
                            .onTapGesture {
                                selectedTask = task
                            }
                        }
                    }
                    .padding(.top)
                }
            }
            .background(AppTheme.background.edgesIgnoringSafeArea(.bottom))
            .navigationTitle("Tasks")
            .navigationBarTitleDisplayMode(.large)
            .onChange(of: viewModel.filter) { viewModel.fetchTasks() }
            .onChange(of: viewModel.searchText) { viewModel.fetchTasks() }
            .onAppear { viewModel.fetchTasks() }
            .sheet(item: $selectedTask) { task in
                TaskDetailView(task: task)
            }
        }
    }
}

struct NewTaskRow: View {
    let task: TaskItem
    let onToggle: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Checkbox
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(task.isCompleted ? AppTheme.secondaryAccent : .gray.opacity(0.5))
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.top, 2)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(task.title)
                    .font(.bodyContent)
                    .strikethrough(task.isCompleted)
                    .foregroundColor(task.isCompleted ? .gray : .primary)
                
                // Metadata line
                HStack {
                    if let due = task.dueDate {
                        Text(due.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption)
                            .foregroundColor(due.isOverdue && !task.isCompleted ? .red : .gray)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(due.isOverdue && !task.isCompleted ? Color.red.opacity(0.1) : Color.gray.opacity(0.1))
                            .cornerRadius(4)
                    }
                    
                    if let tags = task.tags, !tags.isEmpty {
                        ForEach(tags) { tag in
                            Text("• \(tag.name)")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
            Spacer()
        }
        .padding()
        .background(AppTheme.secondaryBackground)
        .cornerRadius(AppTheme.cornerRadius)
    }
}
