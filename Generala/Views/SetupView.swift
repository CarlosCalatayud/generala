import SwiftUI
import GeneralaKit

/// Jugador en el formulario de alta.
struct PlayerDraft: Identifiable, Hashable {
    let id = UUID()
    var name: String
}

/// Alta rápida: «Anita que hasés» y «Meme la combativa» por defecto, editables, reordenables y de 2 a 6.
struct SetupView: View {
    @Environment(GameController.self) private var controller
    @State private var drafts = [PlayerDraft(name: "Anita que hasés"), PlayerDraft(name: "Meme la combativa")]
    @FocusState private var focusedID: PlayerDraft.ID?

    private var validationError: GameError? {
        Game.validate(names: drafts.map(\.name))
    }

    var body: some View {
        List {
            Section {
                ForEach($drafts) { $draft in
                    HStack(spacing: 12) {
                        Text("\(position(of: draft.id))")
                            .font(.headline)
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                            .frame(minWidth: 20)
                            .accessibilityHidden(true)
                        TextField("Nombre", text: $draft.name)
                            .font(.title3)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .submitLabel(isLast(draft.id) ? .done : .next)
                            .focused($focusedID, equals: draft.id)
                            .onSubmit { focusNext(after: draft.id) }
                            .accessibilityLabel("Nombre del jugador \(position(of: draft.id))")
                    }
                    .frame(minHeight: 44)
                    .deleteDisabled(drafts.count <= Game.playerRange.lowerBound)
                }
                .onMove { drafts.move(fromOffsets: $0, toOffset: $1) }
                .onDelete { drafts.remove(atOffsets: $0) }

                Button {
                    addPlayer()
                } label: {
                    Label("Añadir jugador", systemImage: "plus.circle.fill")
                        .frame(minHeight: 44)
                }
                .disabled(drafts.count >= Game.playerRange.upperBound)
            } header: {
                Text("Jugadores (\(drafts.count) de \(Game.playerRange.upperBound))")
            } footer: {
                Text("Cada jugador es una columna de la planilla, en este orden. Arrastra ≡ para reordenar y toca − para quitar.")
            }

            if let validationError {
                Section {
                    Label(validationError.message, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(Theme.scratch)
                }
            }
        }
        .environment(\.editMode, .constant(.active))
        .navigationTitle("Nueva partida")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button {
                controller.startGame(names: drafts.map(\.name))
            } label: {
                WideButtonLabel(title: "Empezar partida", systemImage: "play.fill")
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(validationError != nil)
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(.bar)
        }
    }

    private func position(of id: PlayerDraft.ID) -> Int {
        (drafts.firstIndex { $0.id == id } ?? 0) + 1
    }

    private func isLast(_ id: PlayerDraft.ID) -> Bool {
        drafts.last?.id == id
    }

    private func focusNext(after id: PlayerDraft.ID) {
        guard let index = drafts.firstIndex(where: { $0.id == id }), index + 1 < drafts.count else {
            focusedID = nil
            return
        }
        focusedID = drafts[index + 1].id
    }

    private func addPlayer() {
        guard drafts.count < Game.playerRange.upperBound else { return }
        let used = Set(drafts.map { Game.cleanName($0.name).lowercased() })
        let number = (1...).first { !used.contains("jugador \($0)") } ?? drafts.count + 1
        let draft = PlayerDraft(name: "Jugador \(number)")
        drafts.append(draft)
        focusedID = draft.id
    }
}
