import SwiftUI

/// Contenedor de una lección: barra de avance, vidas, el ejercicio en turno
/// y la barra de respuesta de abajo.
struct LeccionView: View {
    @StateObject private var modelo: LeccionViewModel
    @Environment(\.dismiss) private var cerrar

    init(modelo: LeccionViewModel) {
        _modelo = StateObject(wrappedValue: modelo)
    }

    var body: some View {
        Group {
            switch modelo.fase {
            case .jugando:   juego
            case .terminada: ResultadoView(modelo: modelo) { cerrar() }
            case .sinVidas:  SinVidasView(modelo: modelo) { cerrar() }
            }
        }
        .onAppear { modelo.reproducirPalabraActual() }
    }

    private var juego: some View {
        VStack(spacing: 0) {
            encabezado
            ScrollView {
                if let paso = modelo.pasoActual {
                    switch paso {
                    case .opcion(let ejercicio):
                        EjercicioOpcionView(ejercicio: ejercicio, modelo: modelo)
                    case .emparejar(let ejercicio):
                        EjercicioEmparejarView(ejercicio: ejercicio, modelo: modelo)
                    }
                }
            }
            if modelo.contestado { barraRespuesta }
        }
        .background(Color(.systemBackground))
    }

    private var encabezado: some View {
        HStack(spacing: 14) {
            Button { cerrar() } label: {
                Image(systemName: "xmark")
                    .font(.headline)
                    .foregroundStyle(Tema.grisTexto)
            }
            .accessibilityLabel("Salir de la lección")
            BarraProgreso(avance: modelo.avance)
            Corazones(vidas: modelo.vidas, total: LeccionViewModel.vidasPorLeccion)
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
    }

    private var barraRespuesta: some View {
        let correcto = esEmparejar || modelo.acerto
        return VStack(spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: correcto ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text(correcto ? "¡Correcto!" : "La respuesta era: \(respuestaCorrecta)")
                        .font(.headline)
                    if !correcto {
                        Text("Vuelve a oírla con el botón lento").font(.caption)
                    }
                }
                Spacer()
            }
            .foregroundStyle(correcto ? Tema.verde : Tema.rojo)

            BotonGrande(titulo: modelo.ultimoPaso ? "Terminar" : "Continuar",
                        color: correcto ? Tema.verde : Tema.rojo,
                        colorBorde: correcto ? Tema.verdeOscuro : Tema.rojoOscuro) {
                modelo.continuar()
            }
        }
        .padding()
        .background(correcto ? Tema.verdeSuave : Tema.rojo.opacity(0.12))
    }

    private var esEmparejar: Bool {
        if case .emparejar = modelo.pasoActual { return true }
        return false
    }

    private var respuestaCorrecta: String {
        if case .opcion(let e) = modelo.pasoActual { return e.respuesta }
        return ""
    }
}
