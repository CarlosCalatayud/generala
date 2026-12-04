import SwiftUI

/// Reglas breves, disponibles desde el inicio y durante la partida.
struct RulesView: View {
    @Environment(\.dismiss) private var dismiss

    private let sections: [(title: String, text: String)] = [
        ("Cómo se usa",
         "Se juega con cinco dados de verdad. Cada jugador tiene hasta tres tiradas por turno y, al terminar, anota el resultado en una casilla libre de su columna (o la tacha con 0 puntos). En la planilla, toca la casilla y elige el valor en el desplegable. Si te equivocas, toca la casilla otra vez para cambiarla o borrarla."),
        ("Del 1 al 6",
         "Elige cuántos dados de esa cara salieron. Con 4, 4, 4, 2 y 6, en la fila del 4 eliges «3 dados» y se anotan 12 puntos."),
        ("Escalera",
         "1-2-3-4-5 o 2-3-4-5-6, en cualquier orden. Armada vale 20 puntos; servida (en la primera tirada), 25."),
        ("Full",
         "Tres dados iguales y otros dos iguales entre sí. Armado vale 30 puntos; servido, 35."),
        ("Póker",
         "Cuatro dados iguales y un quinto distinto. Armado vale 40 puntos; servido, 45."),
        ("Generala",
         "Cinco dados iguales en la segunda o tercera tirada: 50 puntos."),
        ("Generala servida",
         "Cinco iguales en la primera tirada del turno: quien la saca gana la partida al instante, sin importar los puntos. Se anota en la fila de Generala eligiendo «Servida»."),
        ("Doble Generala",
         "Otra Generala después de haber anotado 50 en Generala. Vale 100 puntos. Una Generala tachada no la habilita."),
        ("Final",
         "Si nadie saca Generala servida, la partida termina cuando todas las casillas de la planilla están anotadas. Gana quien sume más puntos; si hay empate, ganan todos los empatados."),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("De 2 a 6 jugadores juegan por turnos, en el orden de las columnas de la planilla.")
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
