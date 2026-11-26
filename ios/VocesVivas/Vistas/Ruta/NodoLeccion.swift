import SwiftUI

/// Un escalón de la ruta. Su aspecto dice de un vistazo si se puede entrar.
struct NodoLeccion: View {
    enum Estado {
        case terminada(perfecta: Bool)
        case actual
        case bloqueada
    }

    let leccion: Leccion
    let estado: Estado
    let accion: () -> Void

    private var color: Color {
        switch estado {
        case .terminada(let perfecta): return perfecta ? Tema.oro : Tema.verde
        case .actual: return Tema.verde
        case .bloqueada: return Tema.gris
        }
    }

    private var colorBorde: Color {
        switch estado {
        case .terminada(let perfecta): return perfecta ? Color.orange.opacity(0.8) : Tema.verdeOscuro
        case .actual: return Tema.verdeOscuro
        case .bloqueada: return Color(.systemGray4)
        }
    }

    private var icono: String {
        switch estado {
        case .terminada(let perfecta): return perfecta ? "star.fill" : "checkmark"
        case .actual: return "play.fill"
        case .bloqueada: return "lock.fill"
        }
    }

    private var bloqueada: Bool {
        if case .bloqueada = estado { return true }
        return false
    }

    var body: some View {
        VStack(spacing: 6) {
            if case .actual = estado {
                Text("EMPEZAR")
                    .font(.caption2.bold())
                    .foregroundStyle(Tema.verdeOscuro)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Tema.verdeSuave, in: Capsule())
            }
            Button(action: { if !bloqueada { accion() } }) {
                ZStack {
                    Circle().fill(colorBorde).frame(width: 68, height: 68).offset(y: 5)
                    Circle().fill(color).frame(width: 68, height: 68)
                    Image(systemName: icono)
                        .font(.title2.bold())
                        .foregroundStyle(bloqueada ? Color(.systemGray) : .white)
                }
            }
            .buttonStyle(.plain)
            .disabled(bloqueada)
            Text(leccion.titulo)
                .font(.caption.bold())
                .foregroundStyle(bloqueada ? Tema.grisTexto : .primary)
                .multilineTextAlignment(.center)
                .frame(width: 110)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Lección \(leccion.titulo), \(textoEstado)")
        .accessibilityAddTraits(bloqueada ? [] : .isButton)
    }

    private var textoEstado: String {
        switch estado {
        case .terminada(let perfecta): return perfecta ? "terminada sin errores" : "terminada"
        case .actual: return "disponible"
        case .bloqueada: return "bloqueada, termina la anterior"
        }
    }
}
