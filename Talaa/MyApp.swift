
import SwiftUI
import SwiftData

@main
struct MyApp: App {

    var body: some Scene {
        WindowGroup {
            ZStack {
                TalAnimatedBackground()

                ContentView()
            }
        }
        .modelContainer(DataStore.container)
    }
}
