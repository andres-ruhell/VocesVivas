import SwiftUI

/// Pantalla de cierre: cuánto se acertó, cuánto XP se ganó y qué se desbloqueó.
struct ResultadoView: View {
    @ObservedObject var modelo: LeccionViewModel
    @EnvironmentObject private var progreso: ProgresoRepositorio
    let cerrar: () -> Void

    private var perfecta: Bool { modelo.aciertos == modelo.total }

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            if modelo.esRepaso {
                Image(systemName: perfecta ? "star.circle.fill" : "checkmark.circle.fill")
                    .font(.system(size: 92))
                    .foregroundStyle(perfecta ? Tema.oro : Tema.verde)
            } else {
                selloNuevo
            }
            VStack(spacing: 6) {
                Text(titulo)
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                Text("\(modelo.aciertos) de \(modelo.total) correctas")
                    .foregroundStyle(Tema.grisTexto)
            }

            HStack(spacing: 12) {
                TarjetaDato(valor: "+\(modelo.xpGanado)", etiqueta: "puntos ganados",
                            icono: "bolt.fill", color: Tema.azul)
                TarjetaDato(valor: "\(progreso.estado.racha)", etiqueta: "días de racha",
                            icono: "flame.fill", color: Tema.oro)
            }
            .padding(.horizontal)

            if !progreso.logrosNuevos.isEmpty {
                VStack(spacing: 10) {
                    Text("DESBLOQUEASTE")
                        .font(.caption2.bold())
                        .foregroundStyle(Tema.grisTexto)
                    ForEach(progreso.logrosNuevos) { logro in
                        HStack(spacing: 10) {
                            Image(systemName: logro.icono).foregroundStyle(Tema.oro)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(logro.titulo).font(.subheadline.bold())
                                Text(logro.detalle).font(.caption2).foregroundStyle(Tema.grisTexto)
                            }
                            Spacer()
                        }
                        .padding(12)
                        .background(Tema.oro.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(.horizontal)
            }

            Spacer()
            BotonGrande(titulo: "Continuar") {
                progreso.logrosNuevos.removeAll()
                cerrar()
            }
            .padding(.horizontal)
            .padding(.bottom, 24)
        }
        .background(Color(.systemBackground))
    }

    private var titulo: String {
        if modelo.esRepaso { return perfecta ? "¡Repaso perfecto!" : "¡Repaso terminado!" }
        return perfecta ? "¡Estampilla sin errores!" : "¡Estampilla sellada!"
    }

    /// La estampilla que se acaba de ganar, puesta como si la estuvieran pegando.
    private var selloNuevo: some View {
        VStack(spacing: 10) {
            EstampillaLeccion(leccion: modelo.leccion,
                              estado: .sellada(perfecta: perfecta, fecha: Date()),
                              accion: {})
                .scaleEffect(1.25)
                .frame(height: 150)
                .allowsHitTesting(false)
            Text("Pegada en \(modelo.leccion.destino.nombre)")
                .font(.caption)
                .foregroundStyle(Tema.grisTexto)
        }
    }
}
