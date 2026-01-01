import SwiftUI

struct CaptureView: View {
    @State var viewModel: CaptureViewModel
    @Environment(\.dismiss) var dismiss
    @State private var captureMode: Int = 0 // 0: Auto, 1: Task, 2: Note
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Segment Control
                Picker("Mode", selection: $captureMode) {
                    Text("Auto").tag(0)
                    Text("Task").tag(1)
                    Text("Note").tag(2)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                
                // Input Area
                VStack(alignment: .leading, spacing: 12) {
                    TextEditor(text: $viewModel.inputText)
                        .frame(height: 200)
                        .font(.bodyContent)
                        .padding(8)
                        .background(AppTheme.secondaryBackground)
                        .cornerRadius(12)
                        .overlay(
                            Text("Type or paste anything...")
                                .foregroundColor(.gray.opacity(0.6))
                                .padding(16)
                                .opacity(viewModel.inputText.isEmpty ? 1 : 0),
                            alignment: .topLeading
                        )
                        .onChange(of: viewModel.inputText) {
                            if captureMode == 0 {
                                viewModel.analyzeText()
                            }
                        }
                    
                    // Smart Metadata Overlay (only for Auto)
                    if captureMode == 0 && !viewModel.inputText.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                Label(viewModel.detectedType == .task ? "Task" : "Note", systemImage: viewModel.detectedType == .task ? "checkmark.circle" : "note.text")
                                    .font(.caption)
                                    .padding(6)
                                    .background(Color.blue.opacity(0.1))
                                    .cornerRadius(6)
                                
                                if let date = viewModel.detectedDate {
                                    Label(date.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
                                        .font(.caption)
                                        .padding(6)
                                        .background(Color.orange.opacity(0.1))
                                        .cornerRadius(6)
                                }
                                
                                ForEach(viewModel.detectedTags, id: \.self) { tag in
                                    Text("#\(tag)")
                                        .font(.caption)
                                        .padding(6)
                                        .background(Color.gray.opacity(0.1))
                                        .cornerRadius(6)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)
                
                // Toolbar
                HStack(spacing: 24) {
                    Button(action: {
                        Task { await viewModel.toggleRecording() }
                    }) {
                        Image(systemName: viewModel.isRecording ? "stop.circle.fill" : "mic.fill")
                            .font(.title2)
                            .foregroundColor(viewModel.isRecording ? .red : AppTheme.primaryAccent)
                    }
                    
                    Button(action: { /* Logic for image/scan */ }) {
                        Image(systemName: "doc.viewfinder")
                            .font(.title2)
                            .foregroundColor(AppTheme.primaryAccent)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                // Action Buttons
                HStack(spacing: 16) {
                    Button(action: { dismiss() }) {
                        Text("Discard")
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    
                    Button(action: {
                        Task {
                            await viewModel.saveItem()
                            dismiss()
                        }
                    }) {
                        Text("Save")
                    }
                    .buttonStyle(primaryButtonStyle())
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationTitle("Capture")
            .navigationBarTitleDisplayMode(.inline)
            .background(AppTheme.background)
        }
    }
}
