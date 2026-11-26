import Foundation

/// Decide qué curso se está viendo y arma la ruta de unidades y lecciones.
@MainActor
final class RutaViewModel: ObservableObject {
    @Published var lenguaElegida: String {
        didSet { UserDefaults.standard.set(lenguaElegida, forKey: Self.clave) }
    }

    private static let clave = "vocesvivas.lengua"
    private let contenido: ContenidoRepositorio

    init(contenido: ContenidoRepositorio = .compartido) {
        self.contenido = contenido
        let guardada = UserDefaults.standard.string(forKey: Self.clave)
        lenguaElegida = guardada ?? contenido.lenguasConCurso.first ?? ""
    }

    var lenguasDisponibles: [String] { contenido.lenguasConCurso }
    var unidades: [Unidad] { contenido.unidades(de: lenguaElegida) }
    var nota: String { contenido.nota }
    var variante: String { unidades.first?.lecciones.first?.variante ?? "" }

    func palabraDelDia() -> Palabra { contenido.palabraDelDia() }

    func totalLecciones() -> Int { contenido.rutaDe(lenguaElegida).count }
}
