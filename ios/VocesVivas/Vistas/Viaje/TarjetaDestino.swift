import SwiftUI
import CoreLocation

/// Una parada del viaje: la página del pasaporte de un pueblo, con sus
/// estampillas pegadas adentro.
struct TarjetaDestino: View {
    let unidad: Unidad
    let numeroDeParada: Int
    let totalDeParadas: Int
    let selladas: Int
    let origen: CLLocationCoordinate2D?
    let estadoDe: (Leccion) -> EstampillaLeccion.Estado
    let abrir: (Leccion) -> Void

    private var completa: Bool { selladas == unidad.lecciones.count }

    private var cerrada: Bool {
        unidad.lecciones.allSatisfy {
            if case .porLlegar = estadoDe($0) { return true }
            return false
        }
    }

    private var kilometros: Int? { unidad.destino.kilometros(desde: origen) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Cenefa(color: completa ? Tema.verdeOscuro : Tema.tinta, alto: 9,
                   opacidad: cerrada ? 0.25 : 0.5)
                .padding(.bottom, 12)

            encabezado
            estampillas.padding(.top, 14)
            pie.padding(.top, 14)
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
        .opacity(cerrada ? 0.72 : 1)
        .padding(.horizontal)
    }

    private var encabezado: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 3) {
                Text("PARADA \(numeroDeParada) DE \(totalDeParadas)")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(completa ? Tema.verdeOscuro : Tema.terracota)
                Text(unidad.destino.nombre)
                    .font(.title3.bold())
                    .foregroundStyle(Tema.tinta)
                Text("\(unidad.destino.estado) · \(unidad.titulo)")
                    .font(.caption)
                    .foregroundStyle(Tema.tintaSuave)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 6) {
                if completa {
                    Label("Visitado", systemImage: "checkmark.seal.fill")
                        .font(.caption2.bold())
                        .foregroundStyle(Tema.verdeOscuro)
                } else if cerrada {
                    Label("Por llegar", systemImage: "hourglass")
                        .font(.caption2.bold())
                        .foregroundStyle(Tema.grisTexto)
                }
                if let kilometros {
                    Text("a \(kilometros) km de ti")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Tema.tintaSuave)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Tema.verdeSuave, in: Capsule())
                        .accessibilityLabel("A \(kilometros) kilómetros de donde estás")
                }
            }
        }
    }

    private var estampillas: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 14)], spacing: 16) {
            ForEach(unidad.lecciones) { leccion in
                EstampillaLeccion(leccion: leccion, estado: estadoDe(leccion)) {
                    abrir(leccion)
                }
            }
        }
    }

    private var pie: some View {
        HStack(spacing: 10) {
            Text("\(selladas) de \(unidad.lecciones.count) estampillas")
                .font(.caption2.bold())
                .foregroundStyle(Tema.tintaSuave)
            BarraProgreso(avance: Double(selladas) / Double(max(unidad.lecciones.count, 1)),
                          color: completa ? Tema.verde : Tema.terracota, alto: 6)
        }
    }
}
