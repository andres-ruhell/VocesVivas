import Foundation

/// Las cuatro formas de preguntar que usa la app.
enum TipoEjercicio: String, Codable {
    case oirYElegirTraduccion       // suena la palabra, se elige qué significa
    case leerEspanolYElegirTermino  // se lee el español, se elige la palabra en la lengua
    case oirYElegirTermino          // suena la palabra, se elige cómo se escribe
    case emparejar                  // unir cuatro pares de palabra y traducción

    var instruccion: String {
        switch self {
        case .oirYElegirTraduccion: return "¿Qué significa?"
        case .leerEspanolYElegirTermino: return "¿Cómo se dice?"
        case .oirYElegirTermino: return "¿Cuál oíste?"
        case .emparejar: return "Une cada palabra con su significado"
        }
    }
}

/// Ejercicio de una respuesta entre varias opciones.
struct EjercicioOpcion: Identifiable, Hashable {
    let id = UUID()
    let tipo: TipoEjercicio
    let palabra: Palabra
    let opciones: [String]
    let respuesta: String

    /// Si es true, la pregunta se oye; si no, se lee.
    var reproduceAudio: Bool { tipo != .leerEspanolYElegirTermino }

    /// Lo que se muestra en grande arriba.
    var enunciado: String {
        tipo == .leerEspanolYElegirTermino ? palabra.traduccion : palabra.termino
    }

    /// En el ejercicio de oído puro la palabra se oculta hasta que se responde.
    var ocultaEnunciado: Bool { tipo == .oirYElegirTermino }
}

/// Ejercicio de unir pares.
struct EjercicioEmparejar: Identifiable, Hashable {
    let id = UUID()
    let palabras: [Palabra]
}

/// Un paso dentro de una lección.
enum Ejercicio: Identifiable, Hashable {
    case opcion(EjercicioOpcion)
    case emparejar(EjercicioEmparejar)

    var id: UUID {
        switch self {
        case .opcion(let e): return e.id
        case .emparejar(let e): return e.id
        }
    }

    /// Las palabras que este paso evalúa, para poder anotarlas en el repaso.
    var palabras: [Palabra] {
        switch self {
        case .opcion(let e): return [e.palabra]
        case .emparejar(let e): return e.palabras
        }
    }
}
