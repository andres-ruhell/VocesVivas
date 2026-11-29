import Foundation

/// Lee `contenido.json` del bundle y lo deja listo para consultarlo.
/// Todo el contenido vive en datos, no en el código: agregar una lengua es
/// agregar un archivo, no programar.
final class ContenidoRepositorio {
    static let compartido = ContenidoRepositorio()

    let nota: String
    let lenguas: [Lengua]
    let lecciones: [Leccion]

    private struct Archivo: Decodable {
        let nota: String
        let lenguas: [Lengua]
        let lecciones: [Leccion]
    }

    private init() {
        guard let url = Bundle.main.url(forResource: "contenido", withExtension: "json"),
              let datos = try? Data(contentsOf: url),
              let archivo = try? JSONDecoder().decode(Archivo.self, from: datos)
        else {
            fatalError("No se pudo leer contenido.json del bundle")
        }
        nota = archivo.nota
        lenguas = archivo.lenguas
        lecciones = archivo.lecciones
    }

    /// Las lenguas que tienen curso, en el orden en que aparecen.
    var lenguasConCurso: [String] {
        var vistas: [String] = []
        for leccion in lecciones where !vistas.contains(leccion.lengua) {
            vistas.append(leccion.lengua)
        }
        return vistas
    }

    /// Las paradas del viaje de una lengua, en orden, con sus lecciones ordenadas.
    func unidades(de lengua: String) -> [Unidad] {
        let suyas = lecciones.filter { $0.lengua == lengua }
        let numeros = Set(suyas.map(\.unidad)).sorted()
        return numeros.map { numero in
            let lecciones = suyas.filter { $0.unidad == numero }.sorted { $0.orden < $1.orden }
            let primera = lecciones.first
            return Unidad(lengua: lengua, numero: numero,
                          titulo: primera?.unidadTitulo ?? "Parada \(numero)",
                          destino: primera?.destino ?? Destino(nombre: "Sin destino", estado: "", lat: 0, lon: 0),
                          lecciones: lecciones)
        }
    }

    /// Las lecciones de una lengua en el orden en que se desbloquean.
    func rutaDe(_ lengua: String) -> [Leccion] {
        unidades(de: lengua).flatMap(\.lecciones)
    }

    var todasLasPalabras: [Palabra] { lecciones.flatMap(\.palabras) }

    func palabra(id: String) -> Palabra? { todasLasPalabras.first { $0.id == id } }

    func leccion(id: String) -> Leccion? { lecciones.first { $0.id == id } }

    /// La misma palabra durante todo el día: el día del año decide cuál.
    func palabraDelDia(_ fecha: Date = Date()) -> Palabra {
        let dia = Calendar.current.ordinality(of: .day, in: .year, for: fecha) ?? 1
        return todasLasPalabras[dia % todasLasPalabras.count]
    }
}
