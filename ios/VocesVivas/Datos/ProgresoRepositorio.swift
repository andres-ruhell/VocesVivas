import Foundation

/// Guarda y consulta el avance del usuario. Es la única pieza que escribe en disco.
final class ProgresoRepositorio: ObservableObject {
    @Published private(set) var estado: EstadoUsuario

    /// Logros recién desbloqueados que la interfaz todavía no ha anunciado.
    @Published var logrosNuevos: [Logro] = []

    private let clave = "vocesvivas.estado"
    private let almacen: UserDefaults
    private let contenido: ContenidoRepositorio

    init(almacen: UserDefaults = .standard, contenido: ContenidoRepositorio = .compartido) {
        self.almacen = almacen
        self.contenido = contenido
        if let datos = almacen.data(forKey: clave),
           let guardado = try? JSONDecoder().decode(EstadoUsuario.self, from: datos) {
            estado = guardado
        } else {
            estado = EstadoUsuario()
        }
    }

    // MARK: - Consultas

    func progreso(de leccion: Leccion) -> ProgresoLeccion? { estado.lecciones[leccion.id] }

    func terminada(_ leccion: Leccion) -> Bool { estado.lecciones[leccion.id] != nil }

    /// Una lección se abre si es la primera de la lengua o si ya se terminó la anterior.
    func desbloqueada(_ leccion: Leccion) -> Bool {
        let ruta = contenido.rutaDe(leccion.lengua)
        guard let i = ruta.firstIndex(of: leccion) else { return false }
        if i == 0 { return true }
        return terminada(ruta[i - 1])
    }

    /// La siguiente lección pendiente de una lengua, que es donde se para el usuario.
    func leccionActual(de lengua: String) -> Leccion? {
        contenido.rutaDe(lengua).first { !terminada($0) }
    }

    func leccionesTerminadas(de lengua: String) -> Int {
        contenido.rutaDe(lengua).filter { terminada($0) }.count
    }

    var totalLeccionesTerminadas: Int { estado.lecciones.count }

    var leccionesPerfectas: Int { estado.lecciones.values.filter(\.perfecta).count }

    var palabrasVistas: Int { estado.memoria.count }

    var palabrasDominadas: Int { estado.memoria.values.filter { $0.nivel >= 4 }.count }

    /// Palabras cuyo momento de repaso ya llegó, las más atrasadas primero.
    func palabrasParaRepasar(ahora: Date = Date(), maximo: Int = 10) -> [Palabra] {
        estado.memoria
            .filter { $0.value.proximoRepaso <= ahora }
            .sorted { $0.value.proximoRepaso < $1.value.proximoRepaso }
            .compactMap { contenido.palabra(id: $0.key) }
            .prefix(maximo)
            .map { $0 }
    }

    func logroDesbloqueado(_ id: String) -> Bool { estado.logros.contains(id) }

    // MARK: - Registro

    /// Anota el resultado de una palabra y recalcula cuándo toca repasarla.
    func anotar(palabra: Palabra, acerto: Bool, ahora: Date = Date()) {
        let previa = estado.memoria[palabra.id]
        estado.memoria[palabra.id] = RepasoServicio.siguiente(desde: previa, acerto: acerto, ahora: ahora)
        guardar()
    }

    /// Cierra una lección: guarda el mejor resultado, suma XP y actualiza la racha.
    @discardableResult
    func registrar(leccion: Leccion, aciertos: Int, total: Int, ahora: Date = Date()) -> Int {
        let anterior = estado.lecciones[leccion.id]
        if aciertos > (anterior?.aciertos ?? -1) {
            estado.lecciones[leccion.id] = ProgresoLeccion(aciertos: aciertos, total: total, fecha: ahora)
        }
        let xpGanado = Puntos.porLeccion(aciertos: aciertos, total: total, repetida: anterior != nil)
        estado.xp += xpGanado
        registrarActividad(ahora: ahora)
        revisarLogros()
        guardar()
        return xpGanado
    }

    /// Suma los puntos de una sesión de repaso.
    func registrarRepaso(aciertos: Int, ahora: Date = Date()) {
        estado.xp += Puntos.porRepaso(aciertos: aciertos)
        registrarActividad(ahora: ahora)
        revisarLogros()
        guardar()
    }

    private func registrarActividad(ahora: Date) {
        let resultado = RachaServicio.actualizar(racha: estado.racha,
                                                 ultimoDia: estado.ultimoDiaActivo,
                                                 hoy: ahora)
        estado.racha = resultado.racha
        estado.ultimoDiaActivo = resultado.ultimoDia
    }

    private func revisarLogros() {
        var nuevos: [Logro] = []
        func desbloquear(_ id: String, _ condicion: Bool) {
            guard condicion, !estado.logros.contains(id) else { return }
            estado.logros.append(id)
            if let logro = Logro.por(id: id) { nuevos.append(logro) }
        }
        desbloquear("primera", totalLeccionesTerminadas >= 1)
        desbloquear("perfecta", leccionesPerfectas >= 1)
        desbloquear("racha3", estado.racha >= 3)
        desbloquear("xp100", estado.xp >= 100)
        desbloquear("unidad", contenido.lenguasConCurso.contains { lengua in
            contenido.unidades(de: lengua).contains { unidad in
                unidad.lecciones.allSatisfy { terminada($0) }
            }
        })
        desbloquear("dosLenguas", contenido.lenguasConCurso.filter { leccionesTerminadas(de: $0) > 0 }.count >= 2)
        if !nuevos.isEmpty { logrosNuevos.append(contentsOf: nuevos) }
    }

    func reiniciar() {
        estado = EstadoUsuario()
        almacen.removeObject(forKey: clave)
    }

    private func guardar() {
        if let datos = try? JSONEncoder().encode(estado) {
            almacen.set(datos, forKey: clave)
        }
    }
}
