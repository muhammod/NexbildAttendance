import SwiftUI
import SwiftData

@main
struct NexbildAttendanceApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Company.self)
    }
}
