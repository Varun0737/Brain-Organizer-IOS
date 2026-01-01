# BrainOS - iOS Smart Workspace

## Requirements
- Xcode 15+ (Required for SwiftData and iOS 17 SDK)
- iOS 17.0+ Target
- Swift 5.9+

## Setup Instructions

1. **Create Xcode Project**
   - Open Xcode and create a new App project named "BrainOS".
   - Ensure "Interface" is **SwiftUI**.
   - Ensure "Language" is **Swift**.
   - Ensure "Storage" is **None** (We generate the SwiftData stack manually, but checking SwiftData is also fine if you replace the generated code).
   - **Important**: Select the folder `/Users/varun/Desktop/Brain OS` (or drag the files into your new project).

2. **Add Files**
   - Drag the `BrainOS` folder (containing Models, Views, etc.) into the Xcode Project Navigator.
   - Ensure "Copy items if needed" is unchecked (since they are already there) or checked if moving them.
   - Make sure all files are added to the "BrainOS" App Target.

3. **Configure Info.plist**
   You must add the following keys to your project's `Info.plist` to enable permissions (even for mocks like EventKit):
   - `Privacy - Calendars Full Access Usage Description` (Value: "BrainOS needs access to show your upcoming events on the dashboard.")
   - `Privacy - Calendars Usage Description` (Legacy fallback)
   - `Privacy - Microphone Usage Description` (Value: "BrainOS uses the microphone to record voice notes.")
   - `Privacy - Speech Recognition Usage Description` (Value: "BrainOS categorizes your voice notes.")

4. **Signing & Capabilities**
   - Go to Project Settings > Signing & Capabilities.
   - Select your Team to sign the app for a physical device.
   - (Optional) Enable "iCloud" -> "CloudKit" if you want to test the Sync (code uses default container, will work locally without it).

5. **Run**
   - Select a Simulator (e.g., iPhone 15 Pro) or Device.
   - Press Cmd+R.

## Troubleshooting
- **Missing Module `SwiftData`**: Ensure your deployment target is set to iOS 17.0 or later.
- **Preview Crashes**: Ensure `BrainOSModelContainer.preview` is being used in preview providers.

## Features implemented
- **Authentication**: Local Email/Pass Login.
- **Onboarding**: 3-page intro.
- **Dashboard**: Today's tasks, Overdue, Calendar integration (Read-only).
- **Capture**: Text/Voice Input with Auto-Classification (Task vs Note).
- **Tasks & Notes**: Full List, Filter, Search, Pin, Delete.
- **Settings**: Profile, Reset Data, AI Assistant Chat (Mock).
