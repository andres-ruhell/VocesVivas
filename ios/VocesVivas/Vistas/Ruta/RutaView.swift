import SwiftUI

/// La pantalla principal: el camino de lecciones de un curso.
struct RutaView: View {
    @EnvironmentObject private var progreso: ProgresoRepositorio
    @StateObject private var modelo = RutaViewModel()
    @State private var leccionAbierta: Leccion?

    /// Desplazamientos que le dan forma de camino en vez de lista.
    private let zigzag: [CGFloat] = [0, 58, 84, 58, 0, -58, -84, -58]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    selectorDeLengua
                    tarjetaPalabraDelDia
                    ForEach(Array(modelo.unidades.enumerated()), id: \.element.id) { indiceUnidad, unidad in
                        bloqueDeUnidad(unidad, indiceUnidad: indiceUnidad)
                    }
                    notaDeContenido
                }
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Aprende")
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

    private var selectorDeLengua: some View {
        VStack(spacing: 6) {
            Picker("Curso", selection: $modelo.lenguaElegida) {
                ForEach(modelo.lenguasDisponibles, id: \.self) { Text($0).tag($0) }
            }
            .pickerStyle(.segmented)
            if !modelo.variante.isEmpty {
                Text("Variante: \(modelo.variante)")
                    .font(.caption2)
                    .foregroundStyle(Tema.grisTexto)
            }
        }
        .padding(.horizontal)
    }

    private var tarjetaPalabraDelDia: some View {
        let palabra = modelo.palabraDelDia()
        return HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("PALABRA DEL DÍA")
                    .font(.caption2.bold())
                    .foregroundStyle(Tema.grisTexto)
                Text(palabra.termino).font(.title3.bold())
                Text(palabra.traduccion).font(.subheadline).foregroundStyle(Tema.grisTexto)
            }
            Spacer()
            Button {
                Reproductor.compartido.reproducir(palabra)
            } label: {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.title2)
                    .foregroundStyle(Tema.verde)
                    .padding(10)
                    .background(Tema.verdeSuave, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Oír \(palabra.termino)")
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: Tema.radio))
        .padding(.horizontal)
    }

    private func bloqueDeUnidad(_ unidad: Unidad, indiceUnidad: Int) -> some View {
        VStack(spacing: 18) {
            encabezadoUnidad(unidad)
            ForEach(Array(unidad.lecciones.enumerated()), id: \.element.id) { i, leccion in
                NodoLeccion(leccion: leccion, estado: estado(de: leccion)) {
                    leccionAbierta = leccion
                }
                .offset(x: zigzag[(indiceUnidad * 2 + i) % zigzag.count])
            }
        }
    }

    private func encabezadoUnidad(_ unidad: Unidad) -> some View {
        let hechas = unidad.lecciones.filter { progreso.terminada($0) }.count
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("UNIDAD \(unidad.numero)")
                        .font(.caption2.bold())
                        .foregroundStyle(.white.opacity(0.85))
                    Text(unidad.titulo).font(.headline).foregroundStyle(.white)
                }
                Spacer()
                Text("\(hechas)/\(unidad.lecciones.count)")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
            }
            BarraProgreso(avance: Double(hechas) / Double(max(unidad.lecciones.count, 1)),
                          color: .white, alto: 8)
        }
        .padding(14)
        .background(Tema.verde, in: RoundedRectangle(cornerRadius: Tema.radio))
        .padding(.horizontal)
    }

    private var notaDeContenido: some View {
        Text(modelo.nota)
            .font(.caption2)
            .foregroundStyle(Tema.grisTexto)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
            .padding(.top, 8)
    }

    private func estado(de leccion: Leccion) -> NodoLeccion.Estado {
        if let hecho = progreso.progreso(de: leccion) {
            return .terminada(perfecta: hecho.perfecta)
        }
        return progreso.desbloqueada(leccion) ? .actual : .bloqueada
    }
}
