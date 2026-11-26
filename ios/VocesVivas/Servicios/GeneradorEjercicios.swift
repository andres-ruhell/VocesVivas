import Foundation

/// Arma los ejercicios de una lección a partir de sus palabras.
/// Varía el tipo de pregunta para que no se conteste en piloto automático.
struct GeneradorEjercicios {
    let universo: [Palabra]   // de dónde salen los distractores

    init(universo: [Palabra] = ContenidoRepositorio.compartido.todasLasPalabras) {
        self.universo = universo
    }

    /// Una lección: una pregunta por palabra, con los tipos rotando, y al final unir pares.
    func paraLeccion(_ leccion: Leccion) -> [Ejercicio] {
        let tipos: [TipoEjercicio] = [.oirYElegirTraduccion, .leerEspanolYElegirTermino, .oirYElegirTermino]
        var pasos: [Ejercicio] = leccion.palabras.enumerated().map { i, palabra in
            .opcion(opcion(para: palabra, tipo: tipos[i % tipos.count]))
        }
        let paraUnir = Array(leccion.palabras.shuffled().prefix(4))
        if paraUnir.count == 4 {
            pasos.append(.emparejar(EjercicioEmparejar(palabras: paraUnir)))
        }
        return pasos
    }

    /// Un repaso: solo preguntas de opción, con las palabras que tocan hoy.
    func paraRepaso(_ palabras: [Palabra]) -> [Ejercicio] {
        let tipos: [TipoEjercicio] = [.oirYElegirTraduccion, .leerEspanolYElegirTermino]
        return palabras.enumerated().map { i, palabra in
            .opcion(opcion(para: palabra, tipo: tipos[i % tipos.count]))
        }
    }

    private func opcion(para palabra: Palabra, tipo: TipoEjercicio) -> EjercicioOpcion {
        let correcta = textoRespuesta(palabra, tipo: tipo)
        let otras = universo
            .filter { $0.id != palabra.id }
            .map { textoRespuesta($0, tipo: tipo) }
            .filter { $0 != correcta }
        let distractores = Array(Set(otras)).shuffled().prefix(3)
        return EjercicioOpcion(tipo: tipo,
                               palabra: palabra,
                               opciones: (distractores + [correcta]).shuffled(),
                               respuesta: correcta)
    }

    /// En dos de los tipos se responde con el español; en el otro, con el término.
    private func textoRespuesta(_ palabra: Palabra, tipo: TipoEjercicio) -> String {
        tipo == .oirYElegirTraduccion ? palabra.traduccion : palabra.termino
    }
}
