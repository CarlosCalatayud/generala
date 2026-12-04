import SwiftUI

/// Bienvenida a pantalla completa con los colores de la bandera argentina.
/// Desaparece sola a los 2 segundos o al tocarla.
struct SplashView: View {
    let onFinish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    private static let celeste = Color(red: 0.45, green: 0.67, blue: 0.87)
    private static let navy = Color(red: 0.05, green: 0.15, blue: 0.35)
    private static let sun = Color(red: 0.96, green: 0.71, blue: 0.0)

    var body: some View {
        VStack(spacing: 0) {
            Self.celeste
            Color.white
                .overlay {
                    VStack(spacing: 12) {
                        Image(systemName: "sun.max.fill")
                            .font(.system(size: 64))
                            .foregroundStyle(Self.sun)
                            .rotationEffect(.degrees(appeared && !reduceMotion ? 360 : 0))
                            .accessibilityHidden(true)
                        Text("AGUANTE\nARGENTINA!!!")
                            .font(.system(size: 54, weight: .black, design: .rounded))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Self.navy)
                            .minimumScaleFactor(0.4)
                            .lineLimit(2)
                            .padding(.horizontal, 16)
                            .scaleEffect(appeared || reduceMotion ? 1 : 0.6)
                    }
                }
            Self.celeste
        }
        .ignoresSafeArea()
        .environment(\.colorScheme, .light)
        .contentShape(Rectangle())
        .onTapGesture(perform: onFinish)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("¡Aguante Argentina!")
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Toca para continuar")
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) { appeared = true }
        }
        .task {
            try? await Task.sleep(for: .seconds(2))
            onFinish()
        }
    }
}

#Preview {
    SplashView {}
}
