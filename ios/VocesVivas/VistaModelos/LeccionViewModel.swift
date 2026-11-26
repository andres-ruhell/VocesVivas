import Foundation

/// Lleva una lección de principio a fin: qué paso toca, cuántas vidas quedan,
/// qué se acertó y cuánto XP se ganó. La vista solo dibuja lo que este objeto dice.
@MainActor
final class LeccionViewModel: ObservableObject {
    enum Fase { case jugando, terminada, sinVidas }

    let leccion: Leccion
    let esRepaso: Bool

    @Published private(set) var pasos: [Ejercicio] = []
    @Published private(set) var indice = 0
    @Published private(set) var vidas: Int
    @Published private(set) var aciertos = 0
    @Published private(set) var fase: Fase = .jugando
    @Published private(set) var xpGanado = 0

    /// Opción elegida en el paso actual; nil mientras no se contesta.
    @Published private(set) var elegida: String?
    /// Errores cometidos dentro del paso actual (importa en el de unir pares).
    @Published private(set) var erroresDelPaso = 0

    static let vidasPorLeccion = 3

    private let progreso: ProgresoRepositorio
    private let reproductor: Reproductor

    init(leccion: Leccion,
         progreso: ProgresoRepositorio,
         esRepaso: Bool = false,
         pasos: [Ejercicio]? = nil,
         reproductor: Reproductor = .compartido) {
        self.leccion = leccion
        self.progreso = progreso
        self.esRepaso = esRepaso
        self.reproductor = reproductor
        self.vidas = Self.vidasPorLeccion
        self.pasos = pasos ?? GeneradorEjercicios().paraLeccion(leccion)
    }

    // MARK: - Estado para la vista

    var pasoActual: Ejercicio? { indice < pasos.count ? pasos[indice] : nil }
    var total: Int { pasos.count }
    var avance: Double { total == 0 ? 0 : Double(indice) / Double(total) }
    var contestado: Bool { elegida != nil }
    var ultimoPaso: Bool { indice + 1 >= total }

    var acerto: Bool {
        guard case .opcion(let e) = pasoActual, let elegida else { return false }
        return elegida == e.respuesta
    }

    // MARK: - Ejercicios de opción

    func reproducirPalabraActual(velocidad: Float = Reproductor.velocidadNormal) {
        guard case .opcion(let e) = pasoActual, e.reproduceAudio else { return }
        reproductor.reproducir(e.palabra, velocidad: velocidad)
    }

    func responder(_ opcion: String) {
        guard case .opcion(let e) = pasoActual, elegida == nil else { return }
        elegida = opcion
        let correcta = opcion == e.respuesta
        if correcta {
            aciertos += 1
        } else {
            vidas -= 1
        }
        progreso.anotar(palabra: e.palabra, acerto: correcta)
    }

    // MARK: - Ejercicio de unir pares

    func parCorrecto(_ palabra: Palabra) {
        progreso.anotar(palabra: palabra, acerto: true)
    }

    func parIncorrecto() {
        erroresDelPaso += 1
        vidas -= 1
        if vidas <= 0 { fase = .sinVidas }
    }

    /// Se llama cuando ya se unieron todos los pares.
    func terminarEmparejar() {
        if erroresDelPaso == 0 { aciertos += 1 }
        elegida = "listo"
    }

    // MARK: - Avanzar

    func continuar() {
        guard fase == .jugando else { return }
        if vidas <= 0 {
            fase = .sinVidas
            return
        }
        if ultimoPaso {
            cerrar()
        } else {
            indice += 1
            elegida = nil
            erroresDelPaso = 0
            reproducirPalabraActual()
        }
    }

    func reintentar() {
        indice = 0
        vidas = Self.vidasPorLeccion
        aciertos = 0
        elegida = nil
        erroresDelPaso = 0
        xpGanado = 0
        fase = .jugando
        pasos = esRepaso
            ? GeneradorEjercicios().paraRepaso(leccion.palabras)
            : GeneradorEjercicios().paraLeccion(leccion)
        reproducirPalabraActual()
    }

    private func cerrar() {
        if esRepaso {
            progreso.registrarRepaso(aciertos: aciertos)
            xpGanado = Puntos.porRepaso(aciertos: aciertos)
        } else {
            xpGanado = progreso.registrar(leccion: leccion, aciertos: aciertos, total: total)
        }
        fase = .terminada
    }
}
