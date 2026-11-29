import Foundation

/// Una meta que se desbloquea sola al cumplirse. Son las medallas del perfil.
struct Logro: Identifiable, Hashable {
    let id: String
    let titulo: String
    let detalle: String
    let icono: String

    static let todos: [Logro] = [
        Logro(id: "primera",    titulo: "Primera palabra", detalle: "Termina tu primera lección",                 icono: "star.fill"),
        Logro(id: "perfecta",   titulo: "Sin un error",    detalle: "Termina una lección sin fallar",             icono: "checkmark.seal.fill"),
        Logro(id: "racha3",     titulo: "Tres días",       detalle: "Practica tres días seguidos",                icono: "flame.fill"),
        Logro(id: "unidad",     titulo: "Destino visitado", detalle: "Sella todas las estampillas de una parada",  icono: "mappin.and.ellipse"),
        Logro(id: "xp100",      titulo: "Cien puntos",     detalle: "Acumula 100 XP",                             icono: "bolt.fill"),
        Logro(id: "dosLenguas", titulo: "Dos lenguas",     detalle: "Avanza en dos viajes distintos",             icono: "globe.americas.fill")
    ]

    static func por(id: String) -> Logro? { todos.first { $0.id == id } }
}
