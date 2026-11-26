import SwiftUI
import UIKit

/// Los colores y medidas de la app en un solo lugar.
enum Tema {
    static let verde        = Color(red: 0.18, green: 0.64, blue: 0.42)
    static let verdeOscuro  = Color(red: 0.12, green: 0.45, blue: 0.29)
    static let verdeSuave   = Color(red: 0.90, green: 0.96, blue: 0.92)
    static let rojo         = Color(red: 0.88, green: 0.35, blue: 0.29)
    static let rojoOscuro   = Color(red: 0.70, green: 0.25, blue: 0.20)
    static let oro          = Color(red: 0.91, green: 0.64, blue: 0.24)
    static let azul         = Color(red: 0.23, green: 0.51, blue: 0.80)
    static let gris         = Color(.systemGray5)
    static let grisTexto    = Color(.secondaryLabel)

    static let riesgoMuyAlto = Color(red: 0.84, green: 0.23, blue: 0.20)
    static let riesgoAlto    = Color(red: 0.93, green: 0.49, blue: 0.19)
    static let riesgoMediano = Color(red: 0.94, green: 0.76, blue: 0.22)
    static let riesgoBajo    = Color(red: 0.30, green: 0.69, blue: 0.40)

    static let radio: CGFloat = 16
    static let grosorBorde: CGFloat = 4   // el borde inferior que da el aire de botón físico
}
