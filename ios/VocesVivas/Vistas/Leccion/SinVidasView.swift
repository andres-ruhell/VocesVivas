import SwiftUI

/// Cuando se acaban los corazones. No castiga: invita a repetir.
struct SinVidasView: View {
    @ObservedObject var modelo: LeccionViewModel
    let cerrar: () -> Void

    var body: some View {
        VStack(spacing: 22) {
            Spacer()
            Image(systemName: "heart.slash.fill")
                .font(.system(size: 84))
                .foregroundStyle(Tema.rojo)
            VStack(spacing: 6) {
                Text("Se acabaron las vidas").font(.title.bold())
                Text("No pasa nada: vuelve a intentarlo y usa el botón lento para oír cada palabra con calma.")
                    .font(.subheadline)
                    .foregroundStyle(Tema.grisTexto)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
            }
            Spacer()
            VStack(spacing: 10) {
                BotonGrande(titulo: "Intentar de nuevo", icono: "arrow.clockwise") {
                    modelo.reintentar()
                }
                Button("Salir de la lección") { cerrar() }
                    .font(.subheadline.bold())
                    .foregroundStyle(Tema.grisTexto)
            }
            .padding(.horizontal)
            .padding(.bottom, 24)
        }
        .background(Color(.systemBackground))
    }
}
