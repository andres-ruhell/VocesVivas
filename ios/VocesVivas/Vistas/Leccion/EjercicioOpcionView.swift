import SwiftUI

/// Ejercicio de una respuesta entre cuatro opciones.
/// Según el tipo, la pregunta se oye, se lee en español o se oye sin ver la palabra.
struct EjercicioOpcionView: View {
    let ejercicio: EjercicioOpcion
    @ObservedObject var modelo: LeccionViewModel

    var body: some View {
        VStack(spacing: 22) {
            Text(ejercicio.tipo.instruccion)
                .font(.title3.bold())
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)

            tarjeta

            VStack(spacing: 10) {
                ForEach(ejercicio.opciones, id: \.self) { opcion in
                    Button { modelo.responder(opcion) } label: {
                        HStack {
                            Text(opcion)
                                .font(.body.weight(.medium))
                                .multilineTextAlignment(.leading)
                            Spacer()
                        }
                        .padding()
                        .background(color(de: opcion), in: RoundedRectangle(cornerRadius: Tema.radio))
                        .overlay(
                            RoundedRectangle(cornerRadius: Tema.radio)
                                .stroke(borde(de: opcion), lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(modelo.contestado)
                }
            }
            .padding(.horizontal)
        }
        .padding(.top, 8)
    }

    private var tarjeta: some View {
        VStack(spacing: 16) {
            if ejercicio.ocultaEnunciado && !modelo.contestado {
                Image(systemName: "waveform")
                    .font(.system(size: 44))
                    .foregroundStyle(Tema.verde)
            } else {
                Text(ejercicio.enunciado)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            if ejercicio.reproduceAudio {
                HStack(spacing: 24) {
                    Button { modelo.reproducirPalabraActual() } label: {
                        Label("Oír", systemImage: "speaker.wave.2.fill")
                    }
                    Button { modelo.reproducirPalabraActual(velocidad: Reproductor.velocidadLenta) } label: {
                        Label("Lento", systemImage: "tortoise.fill")
                    }
                }
                .buttonStyle(.bordered)
                .tint(Tema.verde)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(Tema.verdeSuave, in: RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal)
    }

    private func color(de opcion: String) -> Color {
        guard modelo.contestado else { return Color(.secondarySystemGroupedBackground) }
        if opcion == ejercicio.respuesta { return Tema.verde.opacity(0.22) }
        if opcion == modelo.elegida { return Tema.rojo.opacity(0.22) }
        return Color(.secondarySystemGroupedBackground)
    }

    private func borde(de opcion: String) -> Color {
        guard modelo.contestado else { return Tema.gris }
        if opcion == ejercicio.respuesta { return Tema.verde }
        if opcion == modelo.elegida { return Tema.rojo }
        return Tema.gris
    }
}
