import SwiftUI

/// Botón ancho con una capa más oscura abajo: se ve pulsable y se hunde al tocarlo.
struct BotonGrande: View {
    let titulo: String
    var color: Color = Tema.verde
    var colorBorde: Color = Tema.verdeOscuro
    var icono: String? = nil
    var habilitado: Bool = true
    let accion: () -> Void

    @State private var hundido = false

    private var colorActivo: Color { habilitado ? color : Tema.gris }
    private var bordeActivo: Color { habilitado ? colorBorde : Color(.systemGray4) }

    var body: some View {
        Button {
            guard habilitado else { return }
            accion()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: Tema.radio)
                    .fill(bordeActivo)
                    .offset(y: Tema.grosorBorde)
                RoundedRectangle(cornerRadius: Tema.radio)
                    .fill(colorActivo)
                    .offset(y: hundido ? Tema.grosorBorde : 0)
                HStack(spacing: 8) {
                    if let icono { Image(systemName: icono) }
                    Text(titulo)
                }
                .font(.headline)
                .foregroundStyle(habilitado ? .white : Color(.systemGray))
                .offset(y: hundido ? Tema.grosorBorde : 0)
            }
            .frame(height: 52)
            .frame(maxWidth: .infinity)
            .padding(.bottom, Tema.grosorBorde)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!habilitado)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in if habilitado { hundido = true } }
                .onEnded { _ in hundido = false }
        )
        .animation(.easeOut(duration: 0.08), value: hundido)
    }
}
