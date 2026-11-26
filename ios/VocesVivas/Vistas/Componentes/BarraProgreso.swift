import SwiftUI

/// Barra de avance redondeada, como la de una lección en curso.
struct BarraProgreso: View {
    let avance: Double
    var color: Color = Tema.verde
    var alto: CGFloat = 14

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Tema.gris)
                Capsule()
                    .fill(color)
                    .frame(width: max(0, min(1, avance)) * geo.size.width)
            }
        }
        .frame(height: alto)
        .animation(.easeOut(duration: 0.25), value: avance)
    }
}
