import Foundation

/// Decide qué viaje se está recorriendo y arma sus paradas con sus lecciones.
@MainActor
final class ViajeViewModel: ObservableObject {
    @Published var lenguaElegida: String {
        didSet { UserDefaults.standard.set(lenguaElegida, forKey: Self.clave) }
    }

    private static let clave = "vocesvivas.lengua"
    private let contenido: ContenidoRepositorio

    init(contenido: ContenidoRepositorio = .compartido) {
        self.contenido = contenido
        let guardada = UserDefaults.standard.string(forKey: Self.clave)
        let disponibles = contenido.lenguasConCurso
        lenguaElegida = (guardada.flatMap { disponibles.contains($0) ? $0 : nil }) ?? disponibles.first ?? ""
    }

    var lenguasDisponibles: [String] { contenido.lenguasConCurso }
    var paradas: [Unidad] { contenido.unidades(de: lenguaElegida) }
    var nota: String { contenido.nota }
    var variante: String { paradas.first?.lecciones.first?.variante ?? "" }

    func palabraDelDia() -> Palabra { contenido.palabraDelDia() }

    func totalLecciones() -> Int { contenido.rutaDe(lenguaElegida).count }
}
