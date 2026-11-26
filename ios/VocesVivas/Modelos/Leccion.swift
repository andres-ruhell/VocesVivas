import Foundation

/// Un grupo de palabras que se estudian juntas. Pertenece a una unidad de una lengua.
struct Leccion: Identifiable, Codable, Hashable {
    let id: String
    let lengua: String
    let unidad: Int
    let unidadTitulo: String
    let titulo: String
    let orden: Int
    let variante: String
    let palabras: [Palabra]
}

/// Agrupa las lecciones de una lengua en bloques, como los capítulos de un curso.
struct Unidad: Identifiable, Hashable {
    let lengua: String
    let numero: Int
    let titulo: String
    let lecciones: [Leccion]

    var id: String { "\(lengua)-u\(numero)" }
}
