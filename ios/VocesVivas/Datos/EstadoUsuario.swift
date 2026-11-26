import Foundation

/// Lo que la app recuerda de una lección terminada.
struct ProgresoLeccion: Codable, Hashable {
    var aciertos: Int
    var total: Int
    var fecha: Date

    var perfecta: Bool { aciertos == total }
}

/// Lo que la app recuerda de una palabra para decidir cuándo repasarla.
struct MemoriaPalabra: Codable, Hashable {
    var nivel: Int          // 0 = recién fallada, 5 = bien aprendida
    var proximoRepaso: Date
    var aciertos: Int
    var fallos: Int
}

/// Todo lo que se guarda en el teléfono. No sale de aquí: no hay cuentas ni servidor de usuarios.
struct EstadoUsuario: Codable {
    var xp: Int = 0
    var racha: Int = 0
    var ultimoDiaActivo: Date?
    var lecciones: [String: ProgresoLeccion] = [:]
    var memoria: [String: MemoriaPalabra] = [:]
    var logros: [String] = []
}
