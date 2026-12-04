import SwiftUI
import GeneralaKit

struct RootView: View {
    @Environment(GameController.self) private var controller

    var body: some View {
        @Bindable var controller = controller
        NavigationStack(path: $controller.path) {
            HomeView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .setup:
                        SetupView()
                    case .game:
                        GameScreen()
                    }
                }
        }
        .alert(
            "Aviso",
            isPresented: Binding(
                get: { controller.errorMessage != nil },
                set: { if !$0 { controller.errorMessage = nil } }
            )
        ) {
            Button("Aceptar", role: .cancel) {}
        } message: {
            Text(controller.errorMessage ?? "")
        }
    }
}

/// Muestra el juego o, si terminó, la pantalla final.
struct GameScreen: View {
    @Environment(GameController.self) private var controller

    var body: some View {
        if let game = controller.game {
            if game.isOver {
                ResultView(game: game)
            } else {
                GameView(game: game)
            }
        } else {
            ContentUnavailableView(
                "No hay partida",
                systemImage: "die.face.5",
                description: Text("Vuelve al inicio para empezar una nueva.")
            )
        }
    }
}
