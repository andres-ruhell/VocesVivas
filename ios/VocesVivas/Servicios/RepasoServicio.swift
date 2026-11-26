import Foundation

/// Repetición espaciada: una palabra acertada tarda más en volver, una fallada vuelve pronto.
/// Es la diferencia entre memorizar para el momento y aprender de verdad.
enum RepasoServicio {
    /// Días que pasan antes de volver a preguntar, según el nivel.
    static let intervalos: [Int] = [0, 1, 2, 4, 7, 15]

    static func intervalo(nivel: Int) -> Int {
        intervalos[min(max(nivel, 0), intervalos.count - 1)]
    }

    static func siguiente(desde previa: MemoriaPalabra?, acerto: Bool, ahora: Date,
                          calendario: Calendar = .current) -> MemoriaPalabra {
        var memoria = previa ?? MemoriaPalabra(nivel: 0, proximoRepaso: ahora, aciertos: 0, fallos: 0)
        if acerto {
            memoria.nivel = min(memoria.nivel + 1, intervalos.count - 1)
            memoria.aciertos += 1
        } else {
            memoria.nivel = max(memoria.nivel - 1, 0)   // fallar baja un escalón, no borra todo
            memoria.fallos += 1
        }
        let dias = intervalo(nivel: memoria.nivel)
        memoria.proximoRepaso = calendario.date(byAdding: .day, value: dias, to: ahora) ?? ahora
        return memoria
    }
}
