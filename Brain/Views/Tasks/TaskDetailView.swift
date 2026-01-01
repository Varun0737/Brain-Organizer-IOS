import SwiftUI

struct TaskDetailView: View {
    @Bindable var task: TaskItem
    @Environment(\.dismiss) var dismiss
    @State private var assignedTags: [Tag] = []
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Details")) {
                    TextField("Title", text: $task.title)
                    TextField("Notes", text: $task.details, axis: .vertical)
                        .lineLimit(3...10)
                }
                
                Section(header: Text("Schedule")) {
                    Toggle("Completed", isOn: $task.isCompleted)
                    
                    DatePicker("Due Date", selection: Binding(
                        get: { task.dueDate ?? Date() },
                        set: { task.dueDate = $0 }
                    ))
                }
                
                Section(header: Text("Tags")) {
                    // MVP Placeholder for Tag selection
                    if let tags = task.tags {
                        ForEach(tags) { tag in
                            Text("#\(tag.name)")
                        }
                    } else {
                        Text("No tags")
                            .foregroundColor(.gray)
                    }
                }
            }
            .navigationTitle("Task Details")
            .navigationBarItems(trailing: Button("Done") {
                dismiss()
            })
        }
    }
}
