import SwiftUI

struct CalendarView: View {
    @State var viewModel: CalendarViewModel
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Interactive Calendar
                DatePicker(
                    "Select Date",
                    selection: $viewModel.selectedDate,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)
                .padding()
                .background(AppTheme.background)
                
                Divider()
                
                // Selected Day Header
                HStack {
                    Text(viewModel.selectedDate.formatted(.dateTime.weekday(.wide).day().month()))
                        .font(.headline)
                        .foregroundColor(AppTheme.textPrimary)
                    Spacer()
                }
                .padding()
                .background(AppTheme.secondaryBackground)
                
                // Items List
                ScrollView {
                    LazyVStack(spacing: 12) {
                        let items = viewModel.itemsForSelectedDate
                        if items.isEmpty {
                            VStack(spacing: 16) {
                                Spacer(minLength: 40)
                                Image(systemName: "calendar.badge.clock")
                                    .font(.system(size: 40))
                                    .foregroundColor(AppTheme.textSecondary.opacity(0.5))
                                Text("No items for this day")
                                    .font(.subheadline)
                                    .foregroundColor(AppTheme.textSecondary)
                            }
                            .padding(.top, 40)
                        } else {
                            ForEach(items) { item in
                                CalendarItemRow(item: item)
                            }
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Calendar")
            .background(AppTheme.background)
            .onAppear {
                Task { await viewModel.loadData() }
            }
            .refreshable {
                await viewModel.loadData()
            }
        }
    }
}

struct CalendarItemRow: View {
    let item: CalendarDisplayItem
    
    var body: some View {
        HStack(spacing: 16) {
            // Time / Type Indicator
            VStack {
                switch item {
                case .event(let event):
                    Text(event.startDate.formatted(date: .omitted, time: .shortened))
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(AppTheme.textPrimary)
                case .task:
                    Image(systemName: "circle")
                        .font(.title3)
                        .foregroundColor(AppTheme.secondaryAccent)
                }
            }
            .frame(width: 60)
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                switch item {
                case .event(let event):
                    Text(event.title)
                        .font(.body)
                        .fontWeight(.semibold)
                    Text(event.endDate.formatted(date: .omitted, time: .shortened))
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                case .task(let task):
                    Text(task.title)
                        .font(.body)
                        .fontWeight(.medium)
                    if let due = task.dueDate {
                        Text("Due: " + due.formatted(date: .omitted, time: .shortened))
                            .font(.caption)
                            .foregroundColor(AppTheme.secondaryAccent)
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .background(AppTheme.secondaryBackground)
        .cornerRadius(12)
        .padding(.horizontal)
        .overlay(
            HStack {
                Rectangle()
                    .fill(itemColor)
                    .frame(width: 4)
                    .cornerRadius(2)
                Spacer()
            }
            .padding(.leading, 16)
        )
    }
    
    var itemColor: Color {
        switch item {
        case .event: return AppTheme.primaryAccent
        case .task: return AppTheme.secondaryAccent
        }
    }
}
