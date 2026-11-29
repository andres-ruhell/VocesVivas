import SwiftUI

/// Las cuatro pestañas de la app.
struct ContentView: View {
    @EnvironmentObject private var progreso: ProgresoRepositorio

    var body: some View {
        TabView {
            ViajeView()
                .tabItem { Label("Viaje", systemImage: "signpost.right.fill") }
            RepasoView(progreso: progreso)
                .tabItem { Label("Repasar", systemImage: "arrow.triangle.2.circlepath") }
            MapaView()
                .tabItem { Label("Mapa", systemImage: "map.fill") }
            PerfilView(progreso: progreso)
                .tabItem { Label("Perfil", systemImage: "person.fill") }
        }
        .tint(Tema.verde)
    }
}
