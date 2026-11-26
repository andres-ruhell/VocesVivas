import Foundation
import CoreLocation

/// Ordena el catálogo de lenguas según haya o no ubicación.
@MainActor
final class MapaViewModel: ObservableObject {
    @Published var seleccionada: Lengua?

    let lenguas: [Lengua]

    init(contenido: ContenidoRepositorio = .compartido) {
        lenguas = contenido.lenguas
    }

    /// Sin ubicación muestra las de mayor riesgo; con ubicación, las más cercanas.
    func ordenadas(desde origen: CLLocationCoordinate2D?) -> [Lengua] {
        guard let origen else {
            return lenguas.sorted { ($0.pesoRiesgo, -$0.hablantes) < ($1.pesoRiesgo, -$1.hablantes) }
        }
        return lenguas.sorted {
            ($0.kilometros(desde: origen) ?? .max) < ($1.kilometros(desde: origen) ?? .max)
        }
    }

    func titulo(hayUbicacion: Bool) -> String {
        hayUbicacion ? "Las más cercanas a ti" : "Lenguas en mayor riesgo"
    }
}
