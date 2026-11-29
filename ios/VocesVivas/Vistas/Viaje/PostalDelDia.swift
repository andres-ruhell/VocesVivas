import SwiftUI

/// La palabra del día, presentada como una postal que llega del destino:
/// su timbre a la izquierda y el botón para oírla a la derecha.
struct PostalDelDia: View {
    let palabra: Palabra

    var body: some View {
        HStack(spacing: 14) {
            timbre
            VStack(alignment: .leading, spacing: 3) {
                Text("POSTAL DEL DÍA")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(Tema.terracota)
                Text(palabra.termino)
                    .font(.title3.bold())
                    .foregroundStyle(Tema.tinta)
                Text(palabra.traduccion)
                    .font(.subheadline)
                    .foregroundStyle(Tema.tintaSuave)
            }
            Spacer(minLength: 4)
            Button {
                Reproductor.compartido.reproducir(palabra)
            } label: {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Tema.verde, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Oír \(palabra.termino)")
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: Tema.radio)
                .fill(Tema.papel)
                .overlay(
                    RoundedRectangle(cornerRadius: Tema.radio)
                        .strokeBorder(Tema.papelSombra, lineWidth: 1)
                )
        )
        .padding(.horizontal)
    }

    private var timbre: some View {
        ZStack {
            ContornoEstampilla(paso: 9, radio: 2.4)
                .fill(Tema.verdeSuave, style: FillStyle(eoFill: true))
            Image(systemName: "mountain.2.fill")
                .font(.system(size: 14))
                .foregroundStyle(Tema.verdeOscuro)
        }
        .frame(width: 36, height: 44)
        .accessibilityHidden(true)
    }
}
