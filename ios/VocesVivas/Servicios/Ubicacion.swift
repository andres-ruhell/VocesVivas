import CoreLocation

/// Envuelve CLLocationManager para pedir el permiso de "mientras se usa la app"
/// y entregar una sola lectura de la ubicación.
final class Ubicacion: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var coordenada: CLLocationCoordinate2D?
    @Published var estado: CLAuthorizationStatus
    @Published var buscando = false

    private let gestor = CLLocationManager()

    override init() {
        estado = gestor.authorizationStatus
        super.init()
        gestor.delegate = self
        gestor.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    var permisoNegado: Bool { estado == .denied || estado == .restricted }

    /// El permiso no contesta en esta llamada: la respuesta llega al delegado,
    /// por eso se recuerda que había una búsqueda en curso.
    func pedirUbicacion() {
        buscando = true
        switch gestor.authorizationStatus {
        case .notDetermined:
            gestor.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            gestor.requestLocation()
        default:
            buscando = false
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        estado = manager.authorizationStatus
        if estado == .authorizedWhenInUse || estado == .authorizedAlways {
            if buscando { manager.requestLocation() }
        } else if estado != .notDetermined {
            buscando = false
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        coordenada = locations.last?.coordinate
        buscando = false
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        buscando = false
    }
}
