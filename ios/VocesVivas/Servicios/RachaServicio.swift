import Foundation

/// Lleva la cuenta de días seguidos practicando.
/// Es lo que convierte el interés en hábito, y el hábito es lo que transmite una lengua.
enum RachaServicio {
    struct Resultado {
        let racha: Int
        let ultimoDia: Date
    }

    static func actualizar(racha: Int, ultimoDia: Date?, hoy: Date,
                           calendario: Calendar = .current) -> Resultado {
        guard let ultimoDia else {
            return Resultado(racha: 1, ultimoDia: hoy)
        }
        if calendario.isDate(ultimoDia, inSameDayAs: hoy) {
            return Resultado(racha: max(racha, 1), ultimoDia: hoy)   // ya contó hoy
        }
        if esElDiaAnterior(ultimoDia, a: hoy, calendario: calendario) {
            return Resultado(racha: racha + 1, ultimoDia: hoy)       // día seguido
        }
        return Resultado(racha: 1, ultimoDia: hoy)                   // se rompió
    }

    /// True si la racha sigue viva al día de hoy.
    static func sigueViva(ultimoDia: Date?, hoy: Date, calendario: Calendar = .current) -> Bool {
        guard let ultimoDia else { return false }
        return calendario.isDate(ultimoDia, inSameDayAs: hoy)
            || esElDiaAnterior(ultimoDia, a: hoy, calendario: calendario)
    }

    private static func esElDiaAnterior(_ dia: Date, a hoy: Date, calendario: Calendar) -> Bool {
        guard let ayer = calendario.date(byAdding: .day, value: -1, to: hoy) else { return false }
        return calendario.isDate(dia, inSameDayAs: ayer)
    }
}
