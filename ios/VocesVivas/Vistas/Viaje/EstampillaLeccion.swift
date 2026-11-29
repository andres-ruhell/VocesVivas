import SwiftUI

/// El contorno dentado de una estampilla de correo: un rectángulo al que se le
/// recortan medias ruedas en los cuatro lados.
struct ContornoEstampilla: Shape {
    var paso: CGFloat = 12
    var radio: CGFloat = 3.4

    func path(in rect: CGRect) -> Path {
        var path = Path(roundedRect: rect, cornerRadius: 4)
        func perforar(a lo: CGFloat, de inicio: CGFloat, hasta fin: CGFloat, horizontal: Bool) {
            let largo = fin - inicio
            let cuantas = max(Int(largo / paso), 2)
            let separacion = largo / CGFloat(cuantas)
            for i in 1..<cuantas {
                let d = inicio + separacion * CGFloat(i)
                let centro = horizontal ? CGPoint(x: d, y: lo) : CGPoint(x: lo, y: d)
                path.addEllipse(in: CGRect(x: centro.x - radio, y: centro.y - radio,
                                           width: radio * 2, height: radio * 2))
            }
        }
        perforar(a: rect.minY, de: rect.minX, hasta: rect.maxX, horizontal: true)
        perforar(a: rect.maxY, de: rect.minX, hasta: rect.maxX, horizontal: true)
        perforar(a: rect.minX, de: rect.minY, hasta: rect.maxY, horizontal: false)
        perforar(a: rect.maxX, de: rect.minY, hasta: rect.maxY, horizontal: false)
        return path
    }
}

/// Una lección dibujada como la estampilla que se pega en la página del destino.
/// Su aspecto dice de un vistazo si ya está sellada, si toca ahora o si todavía
/// no se llega a ese punto del viaje.
struct EstampillaLeccion: View {
    enum Estado {
        case sellada(perfecta: Bool, fecha: Date?)
        case abierta
        case porLlegar
    }

    let leccion: Leccion
    let estado: Estado
    let accion: () -> Void

    private var cerrada: Bool {
        if case .porLlegar = estado { return true }
        return false
    }

    private var sellada: Bool {
        if case .sellada = estado { return true }
        return false
    }

    private var perfecta: Bool {
        if case .sellada(let p, _) = estado { return p }
        return false
    }

    private var tintaSello: Color { perfecta ? Tema.oro : Tema.terracota }

    private var colorTexto: Color { cerrada ? Tema.grisTexto : Tema.tinta }

    private var colorBorde: Color {
        switch estado {
        case .sellada:  return Tema.tinta.opacity(0.45)
        case .abierta:  return Tema.verde
        case .porLlegar: return Color(.systemGray3)
        }
    }

    /// Un dibujito para cada tema, para que la estampilla se reconozca de lejos.
    private var icono: String {
        let t = leccion.titulo.lowercased()
        if t.contains("saludo")     { return "hand.wave.fill" }
        if t.contains("familia")    { return "figure.2.and.child.holdinghands" }
        if t.contains("naturaleza") { return "leaf.fill" }
        if t.contains("casa")       { return "house.fill" }
        if t.contains("diaria")     { return "sun.horizon.fill" }
        return "text.bubble.fill"
    }

    /// Cada estampilla se pega un poco chueca, como las de verdad.
    private var inclinacion: Double {
        let opciones: [Double] = [-2.6, 1.8, -1.4, 2.4]
        return opciones[abs(leccion.id.hashValue) % opciones.count]
    }

    var body: some View {
        Button(action: { if !cerrada { accion() } }) {
            contenido
        }
        .buttonStyle(.plain)
        .disabled(cerrada)
        .rotationEffect(.degrees(cerrada ? 0 : inclinacion))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Estampilla \(leccion.titulo), \(textoEstado)")
        .accessibilityAddTraits(cerrada ? [] : .isButton)
    }

    private var contenido: some View {
        ZStack {
            // Blanca sobre el papel crema de la página: así se ve el dentado.
            ContornoEstampilla()
                .fill(cerrada ? Color(red: 0.93, green: 0.92, blue: 0.90) : .white,
                      style: FillStyle(eoFill: true))
                .shadow(color: .black.opacity(cerrada ? 0.04 : 0.13), radius: 3, x: 0, y: 2)

            RoundedRectangle(cornerRadius: 2)
                .strokeBorder(colorBorde.opacity(0.7),
                              style: StrokeStyle(lineWidth: 1, dash: cerrada ? [3, 3] : []))
                .padding(9)

            VStack(spacing: 4) {
                Image(systemName: cerrada ? "lock.fill" : icono)
                    .font(.system(size: 17))
                    .foregroundStyle(cerrada ? Color(.systemGray) : Tema.verdeOscuro)
                Text(leccion.titulo)
                    .font(.caption.bold())
                    .foregroundStyle(colorTexto)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                if !sellada {
                    Text(pie)
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(cerrada ? Tema.grisTexto : Tema.tintaSuave)
                        .textCase(.uppercase)
                }
            }
            .padding(.horizontal, 14)
            .offset(y: sellada ? -16 : 0)

            if sellada { marcaDeSello }
        }
        .frame(width: 150, height: 112)
    }

    /// El sello de tinta: va girado y debajo del título, como el de un pasaporte.
    private var marcaDeSello: some View {
        VStack(spacing: 0) {
            Text(perfecta ? "SIN ERRORES" : "SELLADO")
                .font(.system(size: 11, weight: .heavy, design: .rounded))
            Text(fechaSello)
                .font(.system(size: 8, weight: .bold, design: .rounded))
        }
        .foregroundStyle(tintaSello)
        .padding(.horizontal, 7)
        .padding(.vertical, 2)
        .overlay(
            RoundedRectangle(cornerRadius: 3)
                .strokeBorder(tintaSello, lineWidth: 1.8)
        )
        .rotationEffect(.degrees(-9))
        .opacity(0.9)
        .offset(y: 25)
        .accessibilityHidden(true)
    }

    private var fechaSello: String {
        if case .sellada(_, let fecha) = estado, let fecha {
            return Self.formato.string(from: fecha).uppercased()
        }
        return ""
    }

    private var pie: String {
        switch estado {
        case .sellada(_, let fecha):
            guard let fecha else { return "visitado" }
            return Self.formato.string(from: fecha)
        case .abierta:
            return "\(leccion.palabras.count) palabras"
        case .porLlegar:
            return "aún no llegas"
        }
    }

    private var textoEstado: String {
        switch estado {
        case .sellada(let p, _): return p ? "sellada sin errores" : "sellada"
        case .abierta:  return "abierta, \(leccion.palabras.count) palabras"
        case .porLlegar: return "cerrada, sella primero la anterior"
        }
    }

    private static let formato: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "es_MX")
        f.dateFormat = "d MMM yyyy"
        return f
    }()
}
