import SwiftUI

struct NoteDetailView: View {
    @Bindable var note: Note
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                TextField("Title", text: $note.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding()
                
                Divider()
                
                TextEditor(text: $note.body)
                    .padding()
                    .font(.bodyContent)
                
                Spacer()
            }
            .background(AppTheme.background)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Done") {
                dismiss()
            })
        }
    }
}
