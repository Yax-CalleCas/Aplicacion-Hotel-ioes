import SwiftUI
import UIKit

// ============================================================================
// Enlace entre el Storyboard y la app.
//
// Toda la navegación vive en `Main.storyboard`:
//   - Login → Panel con el segue "IrAlPanel".
//   - Login → Registro con el segue "IrARegistro".
//   - El `UITabBarController` declara sus pestañas como escenas del storyboard
//     (relaciones), y `PanelPrincipalController` muestra las que corresponden
//     al rol del usuario.
//   - Cada pantalla es un `ModuloViewController` instanciado desde una escena
//     del storyboard con `storyboardID` = valor de `Modulo`.
//
// Las pantallas siguen siendo SwiftUI (lógica y datos intactos); lo que se
// centraliza en el storyboard es la estructura y la navegación.
// ============================================================================

/// Pantallas de la app, enlazadas 1:1 con escenas de `Main.storyboard`.
enum Modulo: String, CaseIterable {
    case buscar
    case misReservas
    case servicioHabitacion
    case misSolicitudes
    case panel
    case habitaciones
    case tareas
    case perfil
    case reportes
    case pagos
    case checkInQR
    case solicitudes
    case notificaciones
    case sedes
    case usuarios

    var titulo: String {
        switch self {
        case .buscar: return "Reservar"
        case .misReservas: return "Mis reservas"
        case .servicioHabitacion: return "Servicio"
        case .misSolicitudes: return "Mis pedidos"
        case .panel: return "Panel"
        case .habitaciones: return "Habitaciones"
        case .tareas: return "Tareas"
        case .perfil: return "Perfil"
        case .reportes: return "Reportes"
        case .pagos: return "Verificar pagos"
        case .checkInQR: return "Check-in con QR"
        case .solicitudes: return "Solicitudes"
        case .notificaciones: return "Notificaciones"
        case .sedes: return "Sedes y fotos"
        case .usuarios: return "Usuarios"
        }
    }

    var icono: String {
        switch self {
        case .buscar: return "magnifyingglass"
        case .misReservas: return "calendar"
        case .servicioHabitacion: return "bell.badge.fill"
        case .misSolicitudes: return "list.bullet.rectangle"
        case .panel: return "square.grid.2x2.fill"
        case .habitaciones: return "bed.double.fill"
        case .tareas: return "sparkles"
        case .perfil: return "person.crop.circle"
        case .reportes: return "chart.bar.fill"
        case .pagos: return "creditcard.fill"
        case .checkInQR: return "qrcode.viewfinder"
        case .solicitudes: return "tray.full.fill"
        case .notificaciones: return "bell.fill"
        case .sedes: return "building.2.fill"
        case .usuarios: return "person.2.fill"
        }
    }
}

/// Identificadores de segue declarados en el storyboard.
enum Segue {
    static let alPanel = "IrAlPanel"
    static let alRegistro = "IrARegistro"

    /// Segue desde el panel hacia una sección (empuja sobre el navegador).
    static func modulo(_ modulo: Modulo) -> String { "IrA_\(modulo.rawValue)" }
}

@MainActor
enum ContextoUI {

    static let sesion = SesionStore()
    static let catalogo = CatalogoStore()
    static let reservas = ReservaStore()
    static let operacion = OperacionStore()
    static let servicio = ServicioStore()
    static let sedeActiva = SedeActivaStore()

    static let storyboard = UIStoryboard(name: "Main", bundle: .main)

    // MARK: - Raíz

    /// Contenedor raíz estable.
    ///
    /// Nunca se reemplaza: el host de SwiftUI es suyo. Dentro cambia el login
    /// o el panel. Reemplazar el `rootViewController` de la ventana destruía
    /// el host de SwiftUI (de ahí el cuelgue).
    static weak var raizActual: ContenedorSesion?

    /// Controlador inicial de la app.
    ///
    /// Muestra el login y salta al panel si ya había una sesión válida.
    static func inicio() -> UIViewController {
        let raiz = ContenedorSesion(nibName: nil, bundle: nil)
        raizActual = raiz
        raiz.agregar(login())

        // Un 401 o un logout manual vuelven al login.
        observadorSesion = NotificationCenter.default.addObserver(
            forName: SesionEventos.sesionTerminada,
            object: nil,
            queue: .main) { _ in
                Task { @MainActor in mostrarLogin() }
            }

        // Solo pruebas de interfaz: fuerza el arranque en el login.
        if UserDefaults.standard.bool(forKey: "UITestResetSesion") {
            Task { @MainActor in
                await sesion.cerrarSesionLocal()
            }
            return raiz
        }

        // Sesión ya restaurada (token válido en Keychain): se salta el login.
        Task { @MainActor in
            if sesion.estado == .desconocido {
                await sesion.restaurarSesion()
            }
            if sesion.estado != .sinSesion {
                mostrarPanel()
            }
        }
        return raiz
    }

    private static func login() -> UIViewController {
        storyboard.instantiateInitialViewController() ?? UIViewController()
    }

    /// Sustituye el contenido de la raíz por el login.
    static func mostrarLogin() {
        raizActual?.mostrarSolo(login())
    }

    /// Sustituye el contenido de la raíz por el tablero del storyboard.
    static func mostrarPanel() {
        raizActual?.mostrarSolo(
            storyboard.instantiateViewController(withIdentifier: "tabbar-vc"))
    }

    private static func ventanaClave() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
    }

    private static var observadorSesion: NSObjectProtocol?

    // MARK: - Pantallas

    /// Vista de un módulo, ya envuelta para incrustar en una escena UIKit.
    ///
    /// El `UIHostingController` se registra para que los `EnlaceModulo` de la
    /// vista empujen las siguientes pantallas del storyboard sobre su navegador.
    static func vista(_ modulo: Modulo) -> UIViewController {
        let contenido: AnyView

        switch modulo {
        case .buscar:
            contenido = AnyView(NavigationStack { BuscarView() })
        case .misReservas:
            contenido = AnyView(NavigationStack { MisReservasView() })
        case .servicioHabitacion:
            contenido = AnyView(NavigationStack { ServicioHabitacionView() })
        case .misSolicitudes:
            contenido = AnyView(NavigationStack { MisSolicitudesView() })
        case .panel:
            contenido = AnyView(NavigationStack { panelOperacion() })
        case .habitaciones:
            contenido = AnyView(HabitacionesView())
        case .tareas:
            contenido = AnyView(TareasView())
        case .perfil:
            contenido = AnyView(perfil())
        case .reportes:
            contenido = AnyView(ReportesView())
        case .pagos:
            contenido = AnyView(PagosPendientesView())
        case .checkInQR:
            contenido = AnyView(CheckInQrView())
        case .solicitudes:
            contenido = AnyView(SolicitudesRecepcionView())
        case .notificaciones:
            contenido = AnyView(NotificacionesView())
        case .sedes:
            contenido = AnyView(SedesAdminView())
        case .usuarios:
            contenido = AnyView(UsuariosAdminView())
        }

        return hostear(contenido)
    }

    /// Abre un módulo empujándolo sobre el navegador indicado.
    static func abrir(_ modulo: Modulo, desde controlador: UIViewController, animado: Bool = true) {
        controlador.navigationController?
            .pushViewController(pantalla(modulo), animated: animado)
    }

    /// Escena del storyboard para el módulo (fuente única de las pantallas).
    static func pantalla(_ modulo: Modulo) -> UIViewController {
        guard let escena = storyboard.instantiateViewController(
            withIdentifier: modulo.rawValue) as? ModuloViewController else {
            return UIViewController()
        }
        return escena
    }

    // MARK: - Apoyo

    /// Envuelve una vista SwiftUI con los stores compartidos.
    static func hostear(_ vista: some View) -> UIViewController {
        let host = UIHostingController(
            rootView: vista
                .environment(sesion)
                .environment(catalogo)
                .environment(reservas)
                .environment(operacion)
                .environment(servicio)
                .environment(sedeActiva))
        host.navigationItem.largeTitleDisplayMode = .never
        return host
    }

    private static func panelOperacion() -> some View {
        if let usuario = sesion.usuario {
            return AnyView(OperacionHomeView(usuario: usuario))
        }
        return AnyView(Text("Inicia sesión para ver el panel.")
            .foregroundStyle(.secondary))
    }

    private static func perfil() -> some View {
        if let usuario = sesion.usuario {
            return AnyView(PerfilView(usuario: usuario))
        }
        return AnyView(Text("Inicia sesión para ver tu perfil.")
            .foregroundStyle(.secondary))
    }
}

/// Escena del storyboard que muestra un módulo.
///
/// El módulo se toma del `Storyboard ID` de la escena, de modo que en
/// Interface Builder cada pantalla es visible y tiene su propio identificador.
final class ModuloViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = TemaUI.fondo

        let modulo = Modulo(rawValue: restorationIdentifier ?? "") ?? .buscar
        let contenido = ContextoUI.vista(modulo)

        // El navegador de la pestaña es el destino de los enlaces internos.
        ControladorActual.establecer(self.navigationController)

        addChild(contenido)
        contenido.view.frame = view.bounds
        contenido.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(contenido.view)
        contenido.didMove(toParent: self)
    }
}

/// Contenedor raíz: permite cambiar de login a panel sin recrear la app.
///
/// Es el `UIViewController` que hospeda el storyboard. Se mantiene aunque la
/// sesión cambie de estado: solo se sustituye su hijo.
final class ContenedorSesion: UIViewController {

    private weak var actual: UIViewController?

    func agregar(_ hijo: UIViewController) {
        addChild(hijo)
        hijo.view.frame = view.bounds
        hijo.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(hijo.view)
        hijo.didMove(toParent: self)
        actual = hijo
    }

    /// Deja un único hijo visible (login o panel) con una transición breve.
    func mostrarSolo(_ nuevo: UIViewController) {
        guard isViewLoaded, nuevo !== actual else { return }

        let anterior = actual
        agregar(nuevo)

        UIView.transition(with: view, duration: 0.28,
                          options: [.transitionCrossDissolve],
                          animations: nil) { _ in
            anterior?.willMove(toParent: nil)
            anterior?.view.removeFromSuperview()
            anterior?.removeFromParent()
        }
    }
}
