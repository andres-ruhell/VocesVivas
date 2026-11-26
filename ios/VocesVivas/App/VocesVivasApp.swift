import SwiftUI

@main
struct VocesVivasApp: App {
    /// Un solo repositorio de progreso para toda la app.
    @StateObject private var progreso = ProgresoRepositorio()

    init() {
        // Enlaza el delegado antes de la primera pantalla, para que las
        // notificaciones se vean también con la app abierta.
        Notificaciones.compartido.revisarEstado()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(progreso)
        }
    }
}
