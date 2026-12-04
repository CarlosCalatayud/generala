import SwiftUI

@main
struct GeneralaApp: App {
    @State private var controller = GameController.makeDefault()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(controller)
        }
    }
}
