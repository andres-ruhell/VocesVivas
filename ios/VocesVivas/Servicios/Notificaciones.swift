import UserNotifications

/// Programa los recordatorios locales: la palabra del día a una hora fija
/// y una prueba a los diez segundos para poder demostrarlo sin esperar.
final class Notificaciones: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    static let compartido = Notificaciones()

    @Published var estado: UNAuthorizationStatus = .notDetermined
    @Published var pendientes: [UNNotificationRequest] = []

    static let idDiario = "recordatorio.diario"
    static let idPrueba = "recordatorio.prueba"

    private let centro = UNUserNotificationCenter.current()

    private override init() {
        super.init()
        centro.delegate = self
    }

    func revisarEstado() {
        centro.getNotificationSettings { ajustes in
            DispatchQueue.main.async { self.estado = ajustes.authorizationStatus }
        }
        revisarPendientes()
    }

    func revisarPendientes() {
        centro.getPendingNotificationRequests { solicitudes in
            DispatchQueue.main.async { self.pendientes = solicitudes }
        }
    }

    func pedirPermiso() {
        centro.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
            self.revisarEstado()
        }
    }

    func programarDiario(hora: Int, minuto: Int) {
        let palabra = ContenidoRepositorio.compartido.palabraDelDia()
        let contenido = UNMutableNotificationContent()
        contenido.title = "Palabra del día"
        contenido.body = "\(palabra.termino) — \(palabra.traduccion). Ábrela para oírla."
        contenido.sound = .default

        var cuando = DateComponents()
        cuando.hour = hora
        cuando.minute = minuto

        centro.add(UNNotificationRequest(
            identifier: Self.idDiario,
            content: contenido,
            trigger: UNCalendarNotificationTrigger(dateMatching: cuando, repeats: true)
        )) { _ in self.revisarPendientes() }
    }

    func programarPrueba(segundos: TimeInterval = 10) {
        let palabra = ContenidoRepositorio.compartido.palabraDelDia()
        let contenido = UNMutableNotificationContent()
        contenido.title = "Prueba de recordatorio"
        contenido.body = "\(palabra.termino) significa \(palabra.traduccion)."
        contenido.sound = .default

        centro.add(UNNotificationRequest(
            identifier: Self.idPrueba,
            content: contenido,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: segundos, repeats: false)
        )) { _ in self.revisarPendientes() }
    }

    func cancelarTodo() {
        centro.removeAllPendingNotificationRequests()
        revisarPendientes()
    }

    /// Sin esto, con la app abierta la notificación se entrega pero no se ve.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async
        -> UNNotificationPresentationOptions {
        [.banner, .sound, .list]
    }
}
