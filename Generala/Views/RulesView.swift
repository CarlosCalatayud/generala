import SwiftUI

/// Reglas breves, disponibles desde el inicio y durante la partida.
struct RulesView: View {
    @Environment(\.dismiss) private var dismiss

    private let sections: [(title: String, text: String)] = [
        ("Turno",
         "Tienes hasta tres tiradas de cinco dados. Entre tiradas, toca un dado para conservarlo (verás un candado) o liberarlo; al volver a tirar solo cambian los dados libres. Tras cualquier tirada, anota el resultado en una categoría libre o tacha una para registrar 0 puntos. El turno termina al registrar una categoría."),
        ("Del 1 al 6",
         "Suma solo los dados de esa cara. Con 4, 4, 4, 2 y 6, el 4 vale 12 puntos (3 dados de 4), el 2 vale 2 y el 6 vale 6. Si no hay dados de esa cara, solo puedes tacharla."),
        ("Escalera",
         "1-2-3-4-5 o 2-3-4-5-6, en cualquier orden. Vale 20 puntos, o 25 si sale en la primera tirada."),
        ("Full",
         "Tres dados iguales y otros dos iguales entre sí. Vale 30 puntos, o 35 en la primera tirada."),
        ("Póker",
         "Cuatro dados iguales y un quinto distinto. Vale 40 puntos, o 45 en la primera tirada."),
        ("Generala",
         "Cinco dados iguales en la segunda o tercera tirada: 50 puntos."),
        ("Generala servida",
         "Si sacas cinco iguales en la primera tirada del turno, ganas la partida al instante, sin importar los puntos ni las categorías usadas."),
        ("Doble Generala",
         "Cinco iguales en la segunda o tercera tirada de un turno posterior a haber anotado 50 en Generala. Vale 100 puntos. Una Generala tachada no la habilita."),
        ("Final",
         "Si nadie saca Generala servida, la partida termina cuando todos completan sus 11 categorías. Gana quien sume más puntos; si hay empate, ganan todos los empatados."),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("De 2 a 6 jugadores se turnan en el mismo iPhone, en el orden en que se apuntaron.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                    ForEach(sections, id: \.title) { section in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(section.title)
                                .font(.headline)
                                .accessibilityAddTraits(.isHeader)
                            Text(section.text)
                                .font(.body)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle("Reglas")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    RulesView()
}
