import Foundation

/// La unidad mínima de aprendizaje: un término en la lengua con su traducción y su audio.
struct Palabra: Identifiable, Codable, Hashable {
    let id: String
    let termino: String
    let traduccion: String
    let audio: String
}
