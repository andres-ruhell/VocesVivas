import AVFoundation

/// Reproduce los audios de las palabras. El botón de tortuga baja la velocidad
/// sin cambiar el tono, que es como se repite una palabra para aprenderla.
final class Reproductor: ObservableObject {
    static let compartido = Reproductor()

    static let velocidadNormal: Float = 1.0
    static let velocidadLenta: Float = 0.5

    private var jugador: AVAudioPlayer?

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    func reproducir(_ nombre: String, velocidad: Float = velocidadNormal) {
        guard let url = Bundle.main.url(forResource: nombre, withExtension: "m4a") else { return }
        jugador?.stop()
        jugador = try? AVAudioPlayer(contentsOf: url)
        jugador?.enableRate = true
        jugador?.rate = velocidad
        jugador?.prepareToPlay()
        jugador?.play()
    }

    func reproducir(_ palabra: Palabra, velocidad: Float = velocidadNormal) {
        reproducir(palabra.audio, velocidad: velocidad)
    }
}
