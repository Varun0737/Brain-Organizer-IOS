import Foundation
import EventKit

struct CalendarEvent: Identifiable {
    let id: String
    let title: String
    let startDate: Date
    let endDate: Date
    let isAllDay: Bool
}

protocol CalendarServiceProtocol {
    func requestAccess() async -> Bool
    func getUpcomingEvents(days: Int) async -> [CalendarEvent]
}

class CalendarService: CalendarServiceProtocol {
    private let store = EKEventStore()
    
    func requestAccess() async -> Bool {
        if #available(iOS 17.0, *) {
             return await withCheckedContinuation { continuation in
                store.requestFullAccessToEvents { granted, error in
                    continuation.resume(returning: granted)
                }
            }
        } else {
            return await withCheckedContinuation { continuation in
                store.requestAccess(to: .event) { granted, error in
                    continuation.resume(returning: granted)
                }
            }
        }
    }
    
    func getUpcomingEvents(days: Int = 7) async -> [CalendarEvent] {
        // Need to check authorization status first in a real app or assume called after efficient check
        let status = EKEventStore.authorizationStatus(for: .event)
        let isAuthorized: Bool
        if #available(iOS 17.0, *) {
            isAuthorized = status == .fullAccess
        } else {
            isAuthorized = status == .authorized
        }
        guard isAuthorized else { return [] }
        
        let now = Date()
        let start = Calendar.current.date(byAdding: .day, value: -365, to: now)!
        let end = Calendar.current.date(byAdding: .day, value: days, to: now)!
        
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
        let ekEvents = store.events(matching: predicate)
        
        return ekEvents.map { ekEvent in
            CalendarEvent(
                id: ekEvent.eventIdentifier,
                title: ekEvent.title,
                startDate: ekEvent.startDate,
                endDate: ekEvent.endDate,
                isAllDay: ekEvent.isAllDay
            )
        }.sorted(by: { $0.startDate < $1.startDate })
    }
}
