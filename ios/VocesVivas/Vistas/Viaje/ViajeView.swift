import SwiftUI

/// La pantalla principal: el pasaporte del viaje. En vez de una fila de
/// escalones, el avance se ve como las paradas de un recorrido por los pueblos
/// donde se habla la lengua, y cada lección sellada deja su estampilla.
struct ViajeView: View {
    @EnvironmentObject private var progreso: ProgresoRepositorio
    @StateObject private var modelo = ViajeViewModel()
    @StateObject private var ubicacion = Ubicacion()
    @State private var leccionAbierta: Leccion?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    selectorDeViaje
                    pasaporte
                    PostalDelDia(palabra: modelo.palabraDelDia())
                    ForEach(Array(modelo.paradas.enumerated()), id: \.element.id) { i, parada in
                        TarjetaDestino(unidad: parada,
                                       numeroDeParada: i + 1,
                                       totalDeParadas: modelo.paradas.count,
                                       selladas: parada.lecciones.filter { progreso.terminada($0) }.count,
                                       origen: ubicacion.coordenada,
                                       estadoDe: estado(de:),
                                       abrir: { leccionAbierta = $0 })
                    }
                    notaDeContenido
                }
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Mi viaje")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { indicadores } }
            .fullScreenCover(item: $leccionAbierta) { leccion in
                LeccionView(modelo: LeccionViewModel(leccion: leccion, progreso: progreso))
            }
        }
    }

    // MARK: - Partes

    private var indicadores: some View {
        HStack(spacing: 8) {
            Pildora(icono: "flame.fill", valor: "\(progreso.estado.racha)", color: Tema.oro)
            Pildora(icono: "bolt.fill", valor: "\(progreso.estado.xp)", color: Tema.azul)
        }
    }

    private var selectorDeViaje: some View {
        Picker("Viaje", selection: $modelo.lenguaElegida) {
            ForEach(modelo.lenguasDisponibles, id: \.self) { Text($0).tag($0) }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
    }

    /// La portada: cuántas estampillas lleva el viaje y qué tan lejos queda.
    private var pasaporte: some View {
        let total = modelo.totalLecciones()
        let hechas = progreso.leccionesTerminadas(de: modelo.lenguaElegida)
        return VStack(alignment: .leading, spacing: 10) {
            Cenefa(color: .white, alto: 9, opacidad: 0.45)
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("PASAPORTE DE LENGUAS")
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundStyle(.white.opacity(0.75))
                    Text(modelo.lenguaElegida)
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                }
                Spacer()
                Text("\(hechas)/\(total)")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
            }
            if !modelo.variante.isEmpty {
                Text("Variante: \(modelo.variante)")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
            }
            BarraProgreso(avance: Double(hechas) / Double(max(total, 1)), color: .white, alto: 7)
            botonDistancia
            Cenefa(color: .white, alto: 9, opacidad: 0.45)
        }
        .padding(16)
        .background(Tema.tinta, in: RoundedRectangle(cornerRadius: Tema.radio))
        .padding(.horizontal)
    }

    @ViewBuilder
    private var botonDistancia: some View {
        if ubicacion.coordenada != nil {
            Label("Cada parada dice a cuántos kilómetros está de ti",
                  systemImage: "location.fill")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.8))
        } else if ubicacion.permisoNegado {
            Label("Sin permiso de ubicación no se calculan las distancias",
                  systemImage: "location.slash")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.8))
        } else {
            Button {
                ubicacion.pedirUbicacion()
            } label: {
                Label(ubicacion.buscando ? "Buscando…" : "¿Qué tan lejos estoy?",
                      systemImage: "location.fill")
                    .font(.caption.bold())
                    .foregroundStyle(Tema.tinta)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(.white, in: Capsule())
            }
            .buttonStyle(.plain)
            .disabled(ubicacion.buscando)
        }
    }

    private var notaDeContenido: some View {
        Text(modelo.nota)
            .font(.caption2)
            .foregroundStyle(Tema.grisTexto)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
            .padding(.top, 4)
    }

    private func estado(de leccion: Leccion) -> EstampillaLeccion.Estado {
        if let hecho = progreso.progreso(de: leccion) {
            return .sellada(perfecta: hecho.perfecta, fecha: hecho.fecha)
        }
        return progreso.desbloqueada(leccion) ? .abierta : .porLlegar
    }
}
