import SwiftUI
import GeneralaKit

struct HomeView: View {
    @Environment(GameController.self) private var controller
    @State private var confirmReplace = false
    @State private var showRules = false

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                header
                    .padding(.top, 48)

                VStack(spacing: 14) {
                    if let game = controller.game, !game.isOver {
                        Button {
                            controller.continueGame()
                        } label: {
                            VStack(spacing: 2) {
                                Label("Continuar partida", systemImage: "play.fill")
                                    .font(.headline)
                                Text("Turno de \(game.currentPlayer.name) · Ronda \(game.currentRound) de \(ScoreCategory.allCases.count)")
                                    .font(.subheadline)
                                    .opacity(0.9)
                            }
                            .frame(maxWidth: .infinity, minHeight: 52)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)

                        Button {
                            confirmReplace = true
                        } label: {
                            WideButtonLabel(title: "Nueva partida", systemImage: "plus")
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                    } else {
                        Button {
                            controller.beginNewGameSetup()
                        } label: {
                            WideButtonLabel(title: "Nueva partida", systemImage: "plus")
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    }

                    Button {
                        showRules = true
                    } label: {
                        WideButtonLabel(title: "Reglas", systemImage: "book")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                }
                .frame(maxWidth: 480)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Inicio")
        .toolbar(.hidden, for: .navigationBar)
        .alert("¿Reemplazar la partida en curso?", isPresented: $confirmReplace) {
            Button("Reemplazar", role: .destructive) {
                controller.beginNewGameSetup()
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("La partida guardada se perderá y no se podrá recuperar.")
        }
        .sheet(isPresented: $showRules) {
            RulesView()
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                DieView(value: 5, isHeld: false, isBlank: false, spin: 0)
                    .frame(width: 56)
                    .rotationEffect(.degrees(-8))
                DieView(value: 6, isHeld: false, isBlank: false, spin: 0)
                    .frame(width: 56)
                    .rotationEffect(.degrees(6))
            }
            .accessibilityHidden(true)

            Text("Generala")
                .font(.largeTitle.weight(.heavy))
                .accessibilityAddTraits(.isHeader)
            Text("Dados para 2 a 6 jugadores en un mismo iPhone, sin conexión.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }
}
