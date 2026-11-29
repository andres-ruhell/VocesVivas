import Foundation

/// Resume el avance del usuario para la pantalla de perfil.
@MainActor
final class PerfilViewModel: ObservableObject {
    struct Dato: Identifiable {
        let id = UUID()
        let valor: String
        let etiqueta: String
        let icono: String
    }

    private let progreso: ProgresoRepositorio
    private let contenido: ContenidoRepositorio

    init(progreso: ProgresoRepositorio, contenido: ContenidoRepositorio = .compartido) {
        self.progreso = progreso
        self.contenido = contenido
    }

    var datos: [Dato] {
        [
            Dato(valor: "\(progreso.palabrasVistas)", etiqueta: "palabras vistas", icono: "text.book.closed.fill"),
            Dato(valor: "\(progreso.estado.xp)", etiqueta: "puntos XP", icono: "bolt.fill"),
            Dato(valor: "\(progreso.totalLeccionesTerminadas)", etiqueta: "estampillas", icono: "mappin.and.ellipse"),
            Dato(valor: "\(progreso.palabrasDominadas)", etiqueta: "palabras dominadas", icono: "checkmark.seal.fill")
        ]
    }

    /// Avance por curso, para la barra de cada lengua.
    func avancePorLengua() -> [(lengua: String, hechas: Int, total: Int)] {
        contenido.lenguasConCurso.map { lengua in
            (lengua, progreso.leccionesTerminadas(de: lengua), contenido.rutaDe(lengua).count)
        }
    }

    func logros() -> [(logro: Logro, desbloqueado: Bool)] {
        Logro.todos.map { ($0, progreso.logroDesbloqueado($0.id)) }
    }

    var rachaViva: Bool {
        RachaServicio.sigueViva(ultimoDia: progreso.estado.ultimoDiaActivo, hoy: Date())
    }
}
