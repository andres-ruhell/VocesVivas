import SwiftUI

/// Ejercicio de unir pares: cuatro palabras de un lado, cuatro significados del otro.
struct EjercicioEmparejarView: View {
    let ejercicio: EjercicioEmparejar
    @ObservedObject var modelo: LeccionViewModel

    @State private var terminos: [Palabra] = []
    @State private var traducciones: [Palabra] = []
    @State private var seleccionado: Palabra?
    @State private var resueltos: Set<String> = []
    @State private var fallido: String?

    var body: some View {
        VStack(spacing: 20) {
            Text(TipoEjercicio.emparejar.instruccion)
                .font(.title3.bold())
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)

            HStack(alignment: .top, spacing: 12) {
                columna(terminos, esTermino: true)
                columna(traducciones, esTermino: false)
            }
            .padding(.horizontal)
        }
        .padding(.top, 8)
        .onAppear {
            terminos = ejercicio.palabras.shuffled()
            traducciones = ejercicio.palabras.shuffled()
        }
    }

    private func columna(_ palabras: [Palabra], esTermino: Bool) -> some View {
        VStack(spacing: 10) {
            ForEach(palabras) { palabra in
                Button { tocar(palabra, esTermino: esTermino) } label: {
                    Text(esTermino ? palabra.termino : palabra.traduccion)
                        .font(.callout.weight(.medium))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .padding(.horizontal, 6)
                        .background(fondo(palabra, esTermino: esTermino),
                                    in: RoundedRectangle(cornerRadius: Tema.radio))
                        .overlay(
                            RoundedRectangle(cornerRadius: Tema.radio)
                                .stroke(borde(palabra, esTermino: esTermino), lineWidth: 2)
                        )
                }
                .buttonStyle(.plain)
                .disabled(resueltos.contains(palabra.id))
                .opacity(resueltos.contains(palabra.id) ? 0.45 : 1)
            }
        }
    }

    private func tocar(_ palabra: Palabra, esTermino: Bool) {
        guard !resueltos.contains(palabra.id) else { return }
        if esTermino {
            seleccionado = palabra
            Reproductor.compartido.reproducir(palabra)
            return
        }
        guard let elegido = seleccionado else { return }
        if elegido.id == palabra.id {
            resueltos.insert(palabra.id)
            seleccionado = nil
            modelo.parCorrecto(palabra)
            if resueltos.count == ejercicio.palabras.count {
                modelo.terminarEmparejar()
            }
        } else {
            fallido = palabra.id
            modelo.parIncorrecto()
            seleccionado = nil
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { fallido = nil }
        }
    }

    private func fondo(_ palabra: Palabra, esTermino: Bool) -> Color {
        if resueltos.contains(palabra.id) { return Tema.verde.opacity(0.22) }
        if fallido == palabra.id { return Tema.rojo.opacity(0.22) }
        if esTermino, seleccionado?.id == palabra.id { return Tema.verdeSuave }
        return Color(.secondarySystemGroupedBackground)
    }

    private func borde(_ palabra: Palabra, esTermino: Bool) -> Color {
        if resueltos.contains(palabra.id) { return Tema.verde }
        if fallido == palabra.id { return Tema.rojo }
        if esTermino, seleccionado?.id == palabra.id { return Tema.verde }
        return Tema.gris
    }
}
