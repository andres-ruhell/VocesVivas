import SwiftUI
import MapKit

/// Mapa de lenguas: dónde se habla cada una y cuáles quedan cerca de ti.
struct MapaView: View {
    @StateObject private var ubicacion = Ubicacion()
    @StateObject private var modelo = MapaViewModel()
    @State private var camara: MapCameraPosition = .region(
        MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 23.0, longitude: -102.0),
                           span: MKCoordinateSpan(latitudeDelta: 22, longitudeDelta: 22))
    )

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                mapa
                controles
                lista
            }
            .navigationTitle("Mapa")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $modelo.seleccionada) { lengua in
                FichaLengua(lengua: lengua, desde: ubicacion.coordenada)
            }
            .onChange(of: ubicacion.coordenada?.latitude) { _, _ in centrar() }
        }
    }

    private var mapa: some View {
        Map(position: $camara) {
            UserAnnotation()
            ForEach(modelo.lenguas) { lengua in
                Annotation(lengua.nombre, coordinate: lengua.coordenada) {
                    Button { modelo.seleccionada = lengua } label: {
                        Circle()
                            .fill(lengua.colorRiesgo)
                            .frame(width: 16, height: 16)
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                            .shadow(radius: 2)
                    }
                    .accessibilityLabel("\(lengua.nombre), riesgo \(lengua.riesgo)")
                }
            }
        }
        .mapControls { MapCompass() }
        .frame(height: 300)
    }

    private var controles: some View {
        VStack(spacing: 10) {
            BotonGrande(titulo: ubicacion.buscando ? "Buscando tu ubicación…" : "¿Qué se habla aquí?",
                        icono: ubicacion.buscando ? nil : "location.fill",
                        habilitado: !ubicacion.buscando) {
                ubicacion.pedirUbicacion()
            }
            if ubicacion.permisoNegado {
                Text("Diste no al permiso de ubicación. Actívalo en Ajustes › Voces Vivas para ver las lenguas cercanas; el mapa sigue funcionando sin él.")
                    .font(.caption)
                    .foregroundStyle(Tema.grisTexto)
                    .multilineTextAlignment(.center)
            }
            leyenda
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private var leyenda: some View {
        HStack(spacing: 12) {
            punto(Tema.riesgoMuyAlto, "muy alto")
            punto(Tema.riesgoAlto, "alto")
            punto(Tema.riesgoMediano, "mediano")
            punto(Tema.riesgoBajo, "no inmediato")
        }
        .foregroundStyle(Tema.grisTexto)
    }

    private func punto(_ color: Color, _ texto: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(texto).font(.system(size: 10))
        }
    }

    private var lista: some View {
        List {
            Section(modelo.titulo(hayUbicacion: ubicacion.coordenada != nil)) {
                ForEach(modelo.ordenadas(desde: ubicacion.coordenada)) { lengua in
                    Button { modelo.seleccionada = lengua } label: {
                        FilaLengua(lengua: lengua,
                                   kilometros: lengua.kilometros(desde: ubicacion.coordenada))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .listStyle(.plain)
    }

    private func centrar() {
        guard let coordenada = ubicacion.coordenada else { return }
        withAnimation {
            camara = .region(MKCoordinateRegion(center: coordenada,
                                                span: MKCoordinateSpan(latitudeDelta: 6, longitudeDelta: 6)))
        }
    }
}

struct FilaLengua: View {
    let lengua: Lengua
    var kilometros: Int?

    var body: some View {
        HStack(spacing: 12) {
            Circle().fill(lengua.colorRiesgo).frame(width: 10, height: 10)
            VStack(alignment: .leading, spacing: 2) {
                Text(lengua.nombre).font(.headline)
                Text(lengua.region).font(.caption).foregroundStyle(Tema.grisTexto)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                if let kilometros {
                    Text("a \(kilometros) km").font(.caption.bold())
                }
                Text("\(lengua.hablantesTexto) hablantes")
                    .font(.caption2)
                    .foregroundStyle(Tema.grisTexto)
            }
        }
        .padding(.vertical, 2)
    }
}

struct FichaLengua: View {
    let lengua: Lengua
    let desde: CLLocationCoordinate2D?
    @Environment(\.dismiss) private var cerrar

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(lengua.autonimo).font(.title2.bold())
                        Text("También llamada \(lengua.nombre)")
                            .font(.caption).foregroundStyle(Tema.grisTexto)
                    }
                }
                Section("Datos") {
                    LabeledContent("Familia", value: lengua.familia)
                    LabeledContent("Región", value: lengua.region)
                    LabeledContent("Hablantes", value: lengua.hablantesTexto)
                    LabeledContent("Riesgo") {
                        HStack(spacing: 6) {
                            Circle().fill(lengua.colorRiesgo).frame(width: 10, height: 10)
                            Text(lengua.riesgo)
                        }
                    }
                    if let km = lengua.kilometros(desde: desde) {
                        LabeledContent("Distancia", value: "\(km) km")
                    }
                }
                Section {
                    Text("El punto del mapa es una referencia de la región, no una frontera. Los límites de los territorios no son oficiales ni legales.")
                        .font(.caption).foregroundStyle(Tema.grisTexto)
                }
            }
            .navigationTitle(lengua.nombre)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Listo") { cerrar() } }
            }
        }
        .presentationDetents([.medium])
    }
}
