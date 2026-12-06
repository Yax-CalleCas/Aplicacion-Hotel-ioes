import SwiftUI

// ============================================================================
// Navegación desde SwiftUI hacia las pantallas del storyboard.
//
// Regla del proyecto: toda la navegación se declara en `Main.storyboard`.
// Cuando una vista SwiftUI necesita abrir una sección (Reportes, Pagos,
// Sedes, etc.) no crea la pantalla directamente: empuja la escena del
// storyboard con su navegador de UIKit.
// ============================================================================

/// Enlace que envuelve una vista SwiftUI para que al pulsarla abra una
/// sección del storyboard en el `UINavigationController` actual.
struct EnlaceModulo<Etiqueta: View>: View {

    let modulo: Modulo
    @ViewBuilder var etiqueta: Etiqueta

    var body: some View {
        Button {
            guard let controlador = ControladorActual.encontrar() else { return }
            ContextoUI.abrir(modulo, desde: controlador)
        } label: {
            etiqueta.contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Localiza el `UIViewController` que aloja la vista SwiftUI actual.
///
/// `UIHostingController` no expone su padre desde SwiftUI, pero la clave de
/// entorno `UIViewController` sí: es la instancia que SwiftUI usa como
/// contenedor y desde ella se sube al navegador.
@MainActor
enum ControladorActual {

    private static weak var cache: UIViewController?

    static func establecer(_ controlador: UIViewController?) {
        cache = controlador
    }

    static func encontrar() -> UIViewController? {
        if let cache { return cache }
        return UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .compactMap(\.rootViewController)
            .first
            .map(masProfundo)
    }

    private static func masProfundo(_ controlador: UIViewController) -> UIViewController {
        if let presentado = controlador.presentedViewController {
            return masProfundo(presentado)
        }
        if let navegador = controlador as? UINavigationController,
           let visible = navegador.visibleViewController {
            return masProfundo(visible)
        }
        if let pestañas = controlador as? UITabBarController,
           let seleccionado = pestañas.selectedViewController {
            return masProfundo(seleccionado)
        }
        return controlador
    }
}

/// Registra el controlador contenedor de cada vista SwiftUI incrustada.
///
/// Se aplica dentro de `ContextoUI.vista(_:)` para que `EnlaceModulo` sepa
/// sobre qué navegador empujar la siguiente escena del storyboard.
struct RegistroControlador: ViewModifier {

    weak var controlador: UIViewController?

    func body(content: Content) -> some View {
        content.onAppear {
            ControladorActual.establecer(controlador)
        }
    }
}

extension View {
    func registrarControlador(_ controlador: UIViewController?) -> some View {
        modifier(RegistroControlador(controlador: controlador))
    }
}
