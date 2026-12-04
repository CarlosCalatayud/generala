import SwiftUI
import GeneralaKit

struct RootView: View {
    @Environment(GameController.self) private var controller
    @State private var showSplash = true

    var body: some View {
        @Bindable var controller = controller
        ZStack {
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

            if showSplash {
                SplashView {
                    withAnimation(.easeOut(duration: 0.4)) { showSplash = false }
                }
                .transition(.opacity)
                .zIndex(1)
            }
        }
    }
}

/// Muestra la planilla y, cuando la partida termina, el resultado en una hoja.
struct GameScreen: View {
    @Environment(GameController.self) private var controller

    var body: some View {
        @Bindable var controller = controller
        if let game = controller.game {
            ScoreTableView(game: game)
                .sheet(isPresented: $controller.showResult) {
                    NavigationStack {
                        ResultView(game: game)
                    }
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
