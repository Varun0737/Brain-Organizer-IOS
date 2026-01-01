# BrainOS Architecture

BrainOS follows a clean **MVVM (Model-View-ViewModel)** architecture with a distinct Service and Repository layer.

## Modules

### 1. **App & Navigation** (`App/`)
- `BrainOSApp`: The entry point. Sets up the dependency injection container and Core Data (SwiftData) stack.
- `ContentView`: Acts as the root coordinator. It manages the high-level state flow: Login -> Onboarding -> TabView Dashboard.

### 2. **Models** (`Models/`)
- Uses **SwiftData** macros (`@Model`) for persistence.
- `TaskItem`: Represents a user task.
- `Note`: Represents a freeform note.
- `Tag`: Many-to-many relationship with Tasks and Notes.
- `UserProfile`: Single record for user settings and state.

### 3. **Data Access** (`Repositories/`)
- Abstracts direct `ModelContext` usage.
- `TaskRepository`: Handles fetching, adding, deleting tasks.
- `NoteRepository`: Handles notes.
- This allows for easier testing and separation of concerns.

### 4. **Business Logic & Services** (`Services/`)
- `TextClassificationService`: Uses `NaturalLanguage` to parse input text into Tasks/Notes and extract dates.
- `AIService` (Mock): Protocol-based service to simulate LLM responses. Can be swapped for OpenAI/Gemini API easily.
- `CalendarService`: Wraps `EventKit` to fetch read-only events.
- `NotificationService`: Manages local notifications for due tasks.

### 5. **ViewModels** (`ViewModels/`)
- `@Observable` (iOS 17+) classes that bind to Views.
- They talk to Repositories and Services, never directly to `ModelContext` if possible (though Repositories pass Entities which are SwiftData objects).
- Dependencies are injected via a `DIContainer`.

### 6. **UI** (`Views/`)
- Pure SwiftUI views.
- grouped by Feature (Dashboard, Tasks, Notes, Settings).
- Use `Helpers/Styles.swift` for consistent design tokens.

## Data Flow
User Input (Capture) -> CaptureViewModel -> TextClassificationService -> Repository -> SwiftData -> UI Updates (via @Query or VM fetch).

## External Integrations
- **Calendar**: Read-only via `EventKit`.
- **Microphone**: Audio recording mocked/stubbed in `CaptureViewModel`.
