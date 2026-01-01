import SwiftUI

struct NoteListView: View {
    @State var viewModel: NoteListViewModel
    @State private var selectedNote: Note?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search
                HStack {
                     Image(systemName: "magnifyingglass")
                         .foregroundColor(.gray)
                     TextField("Search notes...", text: $viewModel.searchText)
                 }
                 .padding(10)
                 .background(AppTheme.secondaryBackground)
                 .cornerRadius(10)
                 .padding()
                
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 20) {
                        
                        // Pinned Section
                        if !viewModel.notes.filter({ $0.isPinned }).isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Label("Pinned", systemImage: "pin.fill")
                                    .font(.headline)
                                    .foregroundColor(AppTheme.primaryAccent)
                                    .padding(.horizontal)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 16) {
                                        ForEach(viewModel.notes.filter({ $0.isPinned })) { note in
                                            NoteCard(note: note)
                                                .onTapGesture { selectedNote = note }
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                        }
                        
                        // All Notes Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("All Notes")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            ForEach(viewModel.notes) { note in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(note.title)
                                            .font(.bodyContent)
                                            .fontWeight(.medium)
                                        Spacer()
                                        if note.isPinned {
                                            Image(systemName: "pin.fill")
                                                .font(.caption)
                                                .foregroundColor(.orange)
                                        }
                                    }
                                    
                                    Text(note.body)
                                        .font(.caption)
                                        .foregroundColor(AppTheme.textSecondary)
                                        .lineLimit(1)
                                    
                                    Divider()
                                }
                                .padding(.horizontal)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    selectedNote = note
                                }
                                .contextMenu {
                                    Button(action: { viewModel.togglePin(note) }) {
                                        Label(note.isPinned ? "Unpin" : "Pin", systemImage: "pin")
                                    }
                                    Button(role: .destructive, action: { viewModel.deleteNote(note) }) {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                    }
                    .padding(.top)
                }
            }
            .navigationTitle("Notes")
            .background(AppTheme.background)
            .onAppear { viewModel.fetchNotes() }
            .onChange(of: viewModel.searchText) { viewModel.fetchNotes() }
            .sheet(item: $selectedNote) { note in
                NoteDetailView(note: note)
            }
        }
    }
}
