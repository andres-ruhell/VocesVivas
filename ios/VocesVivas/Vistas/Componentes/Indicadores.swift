import SwiftUI

/// Los corazones que quedan en la lección.
struct Corazones: View {
    let vidas: Int
    let total: Int

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "heart.fill").foregroundStyle(Tema.rojo)
            Text("\(max(vidas, 0))")
                .font(.subheadline.bold())
                .foregroundStyle(Tema.rojo)
                .contentTransition(.numericText())
        }
        .accessibilityLabel("Te quedan \(max(vidas, 0)) de \(total) vidas")
    }
}

/// Pastilla de un número con su icono: racha, XP, lo que sea.
struct Pildora: View {
    let icono: String
    let valor: String
    var color: Color = Tema.oro

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icono)
            Text(valor).font(.subheadline.bold())
        }
        .foregroundStyle(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(color.opacity(0.14), in: Capsule())
    }
}

/// Tarjeta de un dato del perfil.
struct TarjetaDato: View {
    let valor: String
    let etiqueta: String
    let icono: String
    var color: Color = Tema.verde

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icono).foregroundStyle(color)
                Text(valor).font(.title2.bold())
            }
            Text(etiqueta)
                .font(.caption)
                .foregroundStyle(Tema.grisTexto)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: Tema.radio))
    }
}
