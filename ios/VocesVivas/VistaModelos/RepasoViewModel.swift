import Foundation

/// Junta las palabras que toca repasar hoy y las convierte en una sesión corta.
@MainActor
final class RepasoViewModel: ObservableObject {
    @Published private(set) var pendientes: [Palabra] = []

    private let progreso: ProgresoRepositorio

    init(progreso: ProgresoRepositorio) {
        self.progreso = progreso
        recalcular()
    }

    func recalcular(ahora: Date = Date()) {
        pendientes = progreso.palabrasParaRepasar(ahora: ahora)
    }

    var hayPendientes: Bool { !pendientes.isEmpty }

    /// Una lección artificial que solo existe para la sesión de repaso.
    func sesion() -> Leccion {
        Leccion(id: "repaso", lengua: "Repaso", unidad: 0, unidadTitulo: "Repaso",
                titulo: "Repaso del día", orden: 0,
                variante: "palabras que ya viste",
                destino: Destino(nombre: "Tu cuaderno", estado: "", lat: 0, lon: 0),
                palabras: pendientes)
    }

    func ejercicios() -> [Ejercicio] {
        GeneradorEjercicios().paraRepaso(pendientes)
    }

    var totalVistas: Int { progreso.palabrasVistas }
    var totalDominadas: Int { progreso.palabrasDominadas }
}
