import Foundation
import SwiftUI
import CoreLocation

/// Una de las agrupaciones lingüísticas del catálogo nacional.
struct Lengua: Identifiable, Codable, Hashable {
    let id: String
    let nombre: String
    let autonimo: String
    let familia: String
    let region: String
    let hablantes: Int
    let riesgo: String
    let lat: Double
    let lon: Double

    var coordenada: CLLocationCoordinate2D { .init(latitude: lat, longitude: lon) }

    var hablantesTexto: String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Locale(identifier: "es_MX")
        return f.string(from: NSNumber(value: hablantes)) ?? "\(hablantes)"
    }

    /// Entre más alto el riesgo, más arriba aparece en las listas.
    var pesoRiesgo: Int {
        switch riesgo {
        case "muy alto": return 0
        case "alto": return 1
        case "mediano": return 2
        default: return 3
        }
    }

    var colorRiesgo: Color {
        switch riesgo {
        case "muy alto": return Tema.riesgoMuyAlto
        case "alto": return Tema.riesgoAlto
        case "mediano": return Tema.riesgoMediano
        default: return Tema.riesgoBajo
        }
    }

    /// Distancia en kilómetros desde un punto, o nil si no hay punto.
    func kilometros(desde origen: CLLocationCoordinate2D?) -> Int? {
        guard let origen else { return nil }
        let a = CLLocation(latitude: origen.latitude, longitude: origen.longitude)
        let b = CLLocation(latitude: lat, longitude: lon)
        return Int(a.distance(from: b) / 1000)
    }
}
