import UIKit

/// Colores del tema (mismos valores que `Tema` en SwiftUI) para las pantallas
/// UIKit del storyboard. Mantener ambos sincronizados evita que el Login
/// nativo y el resto de la app se vean como dos aplicaciones distintas.
enum TemaUI {

    static let azul = UIColor(red: 0.04, green: 0.28, blue: 0.47, alpha: 1)
    static let azulOscuro = UIColor(red: 0.02, green: 0.16, blue: 0.29, alpha: 1)
    static let dorado = UIColor(red: 0.79, green: 0.60, blue: 0.18, alpha: 1)

    static let tinta = UIColor(red: 0.07, green: 0.10, blue: 0.20, alpha: 1)
    static let tintaSuave = UIColor(red: 0.42, green: 0.47, blue: 0.58, alpha: 1)
    static let tintaFondo = UIColor(red: 0.93, green: 0.96, blue: 0.99, alpha: 1)
    static let azulSuave = UIColor(red: 0.20, green: 0.42, blue: 0.95, alpha: 1)

    static let fondo = UIColor { trazo in
        trazo.userInterfaceStyle == .dark
            ? UIColor(red: 0.07, green: 0.08, blue: 0.10, alpha: 1)
            : UIColor(white: 0.97, alpha: 1)
    }
    static let superficie = UIColor { trazo in
        trazo.userInterfaceStyle == .dark
            ? UIColor(red: 0.12, green: 0.13, blue: 0.16, alpha: 1)
            : .white
    }
    static let texto = UIColor { trazo in
        trazo.userInterfaceStyle == .dark ? UIColor(white: 0.95, alpha: 1) : tinta
    }
    static let textoSecundario = UIColor { trazo in
        trazo.userInterfaceStyle == .dark ? UIColor(white: 0.66, alpha: 1) : tintaSuave
    }
    static let borde = UIColor { trazo in
        trazo.userInterfaceStyle == .dark ? UIColor(white: 1, alpha: 0.12) : UIColor(white: 0, alpha: 0.06)
    }

    static let bordeClaro = UIColor(red: 0.82, green: 0.88, blue: 0.96, alpha: 1)
    static let sombraAzul = UIColor(red: 0.60, green: 0.70, blue: 0.86, alpha: 1)

    static let exito = UIColor(red: 0.02, green: 0.47, blue: 0.34, alpha: 1)
    static let alerta = UIColor(red: 0.78, green: 0.45, blue: 0.03, alpha: 1)
    static let peligro = UIColor(red: 0.72, green: 0.14, blue: 0.14, alpha: 1)
    static let info = UIColor(red: 0.11, green: 0.36, blue: 0.60, alpha: 1)
}
