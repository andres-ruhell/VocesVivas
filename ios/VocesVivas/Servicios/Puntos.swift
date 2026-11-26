import Foundation

/// Las reglas de puntos, en un solo lugar para poder cambiarlas sin tocar las pantallas.
enum Puntos {
    static let porLeccionNueva = 15
    static let porLeccionRepetida = 5
    static let bonoSinErrores = 5
    static let porPalabraRepasada = 2

    static func porLeccion(aciertos: Int, total: Int, repetida: Bool) -> Int {
        var xp = repetida ? porLeccionRepetida : porLeccionNueva
        if aciertos == total { xp += bonoSinErrores }
        return xp
    }

    static func porRepaso(aciertos: Int) -> Int { aciertos * porPalabraRepasada }
}
