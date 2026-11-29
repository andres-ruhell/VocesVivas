import SwiftUI

/// Una greca escalonada, el adorno geométrico de los telares y las fachadas
/// de Mitla. Se repite a lo ancho y separa las secciones del pasaporte.
struct Greca: Shape {
    /// Ancho de un escalón completo. Más chico, greca más apretada.
    var modulo: CGFloat = 26

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let alto = rect.height
        var x = rect.minX
        path.move(to: CGPoint(x: x, y: alto))
        while x < rect.maxX {
            let m = modulo
            // Sube en dos escalones y baja en dos: la figura de pirámide.
            path.addLine(to: CGPoint(x: x + m * 0.18, y: alto))
            path.addLine(to: CGPoint(x: x + m * 0.18, y: alto * 0.5))
            path.addLine(to: CGPoint(x: x + m * 0.36, y: alto * 0.5))
            path.addLine(to: CGPoint(x: x + m * 0.36, y: 0))
            path.addLine(to: CGPoint(x: x + m * 0.64, y: 0))
            path.addLine(to: CGPoint(x: x + m * 0.64, y: alto * 0.5))
            path.addLine(to: CGPoint(x: x + m * 0.82, y: alto * 0.5))
            path.addLine(to: CGPoint(x: x + m * 0.82, y: alto))
            path.addLine(to: CGPoint(x: x + m, y: alto))
            x += m
        }
        return path
    }
}

/// La greca ya lista para poner como cenefa, con su color y su grosor.
struct Cenefa: View {
    var color: Color = Tema.tinta
    var alto: CGFloat = 10
    var opacidad: Double = 0.55

    var body: some View {
        Greca()
            .stroke(color.opacity(opacidad), style: StrokeStyle(lineWidth: 2, lineJoin: .miter))
            .frame(height: alto)
            .clipped()
            .accessibilityHidden(true)
    }
}
