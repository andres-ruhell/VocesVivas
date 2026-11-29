import Foundation
import CoreLocation

/// El pueblo al que lleva una unidad del viaje. Las lecciones de esa unidad
/// pasan todas por aquí, y el mapa y el GPS usan sus coordenadas.
struct Destino: Codable, Hashable {
    let nombre: String
    let estado: String
    let lat: Double
    let lon: Double

    var coordenada: CLLocationCoordinate2D { .init(latitude: lat, longitude: lon) }

    /// Distancia en kilómetros desde un punto, o nil si todavía no hay ubicación.
    func kilometros(desde origen: CLLocationCoordinate2D?) -> Int? {
        guard let origen else { return nil }
        let a = CLLocation(latitude: origen.latitude, longitude: origen.longitude)
        let b = CLLocation(latitude: lat, longitude: lon)
        return Int((a.distance(from: b) / 1000).rounded())
    }
}

/// Un grupo de palabras que se estudian juntas. Terminarla deja una estampilla
/// sellada en la página del destino.
struct Leccion: Identifiable, Codable, Hashable {
    let id: String
    let lengua: String
    let unidad: Int
    let unidadTitulo: String
    let titulo: String
    let orden: Int
    let variante: String
    let destino: Destino
    let palabras: [Palabra]
}

/// Las lecciones de una lengua agrupadas por destino: cada unidad es una parada
/// del viaje y una página del pasaporte.
struct Unidad: Identifiable, Hashable {
    let lengua: String
    let numero: Int
    let titulo: String
    let destino: Destino
    let lecciones: [Leccion]

    var id: String { "\(lengua)-u\(numero)" }
}
