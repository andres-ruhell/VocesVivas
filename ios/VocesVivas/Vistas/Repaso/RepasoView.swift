import SwiftUI

/// La pestaña de repaso: trae de vuelta las palabras que tocan hoy.
struct RepasoView: View {
    @EnvironmentObject private var progreso: ProgresoRepositorio
    @StateObject private var modelo: RepasoViewModel
    @State private var sesionAbierta: Leccion?

    init(progreso: ProgresoRepositorio) {
        _modelo = StateObject(wrappedValue: RepasoViewModel(progreso: progreso))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    HStack(spacing: 12) {
                        TarjetaDato(valor: "\(modelo.totalVistas)", etiqueta: "palabras vistas",
                                    icono: "book.fill", color: Tema.azul)
                        TarjetaDato(valor: "\(modelo.totalDominadas)", etiqueta: "ya dominadas",
                                    icono: "checkmark.seal.fill", color: Tema.verde)
                    }
                    .padding(.horizontal)

                    if modelo.hayPendientes {
                        tarjetaPendientes
                    } else {
                        sinPendientes
                    }

                    explicacion
                }
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Repasar")
            .onAppear { modelo.recalcular() }
            .fullScreenCover(item: $sesionAbierta, onDismiss: { modelo.recalcular() }) { sesion in
                LeccionView(modelo: LeccionViewModel(leccion: sesion,
                                                     progreso: progreso,
                                                     esRepaso: true,
                                                     pasos: modelo.ejercicios()))
            }
        }
    }

    private var tarjetaPendientes: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.title2)
                    .foregroundStyle(Tema.azul)
                VStack(alignment: .leading, spacing: 2) {
                    Text(modelo.pendientes.count == 1
                         ? "1 palabra para hoy"
                         : "\(modelo.pendientes.count) palabras para hoy")
                        .font(.headline)
                    Text("Son las que ya viste y toca refrescar")
                        .font(.caption)
                        .foregroundStyle(Tema.grisTexto)
                }
            }
            FlujoPalabras(palabras: modelo.pendientes)
            BotonGrande(titulo: "Empezar repaso", color: Tema.azul,
                        colorBorde: Tema.azul.opacity(0.65)) {
                sesionAbierta = modelo.sesion()
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: Tema.radio))
        .padding(.horizontal)
    }

    private var sinPendientes: some View {
        VStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 52))
                .foregroundStyle(Tema.verde)
            Text("Nada que repasar por ahora").font(.headline)
            Text(modelo.totalVistas == 0
                 ? "Termina tu primera lección y aquí aparecerán las palabras para refrescar."
                 : "Vuelve mañana: cada palabra regresa cuando toca.")
                .font(.subheadline)
                .foregroundStyle(Tema.grisTexto)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: Tema.radio))
        .padding(.horizontal)
    }

    private var explicacion: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("¿Cómo funciona?").font(.subheadline.bold())
            Text("Cuando aciertas una palabra, tarda más en volver: primero al día siguiente, luego a los 2, 4, 7 y 15 días. Si la fallas, regresa pronto. Así se aprende de verdad en lugar de memorizar para el momento.")
                .font(.caption)
                .foregroundStyle(Tema.grisTexto)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: Tema.radio))
        .padding(.horizontal)
    }
}

/// Muestra las palabras pendientes como etiquetas que se acomodan solas.
private struct FlujoPalabras: View {
    let palabras: [Palabra]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(palabras) { palabra in
                    Text(palabra.termino)
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Tema.azul.opacity(0.12), in: Capsule())
                        .foregroundStyle(Tema.azul)
                }
            }
        }
    }
}
