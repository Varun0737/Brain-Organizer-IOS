import SwiftUI
import SwiftData

@main
struct BrainOSApp: App {
    let container: BrainOSModelContainer
    let diContainer: DIContainer
    
    init() {
        self.container = BrainOSModelContainer.shared
        self.diContainer = DIContainer(modelContext: container.container.mainContext)
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView(diContainer: diContainer)
                .environmentObject(diContainer)
        }
        .modelContainer(container.container)
    }
}
