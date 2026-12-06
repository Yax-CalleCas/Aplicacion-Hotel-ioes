import SwiftUI
import Combine
import FirebaseCore

/// Punto de entrada de la app del hotel.
///
/// La navegación vive en `Main.storyboard`. SwiftUI conserva el ciclo de vida
/// de la app (`@main`, AppDelegate para Facebook, Firebase opcional) y se
/// limita a presentar la raíz del storyboard: `ContextoUI.inicio()`.
@main
struct HotelAppMain: App {

    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    init() {
        // Firebase se inicializa una sola vez por proceso.
        // `GoogleService-Info.plist` está en .gitignore (contiene credenciales):
        // en un clon recién bajado no existe, y `configure()` lanzaría una
        // excepción al arrancar. Sin el plist la app sigue funcionando con el
        // login propio del backend; solo se saltan Analytics y Crashlytics.
        if FirebaseApp.app() == nil,
           Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil {
            FirebaseApp.configure()
        }

        // Solo pruebas de interfaz: `-UITestResetSesion` borra el token del
        // Keychain y la cache local para que el arranque muestre el login.
        // Sin el argumento no cambia nada en ejecución normal (ver `inicio()`).
        Task { await NotificacionService.solicitarPermiso() }
    }

    var body: some Scene {
        WindowGroup {
            RaizStoryboard()
                .ignoresSafeArea()
                .onChange(of: ContextoUI.sesion.estado) { _, nuevo in
                    // Los stores son compartidos con las pantallas del
                    // storyboard: al quedar sin sesión se vacían en memoria.
                    guard nuevo == .sinSesion else { return }
                    ContextoUI.reservas.limpiar()
                    ContextoUI.operacion.limpiar()
                    ContextoUI.servicio.limpiar()
                    ContextoUI.catalogo.limpiar()
                    ContextoUI.sedeActiva.limpiar()
                }
        }
    }
}

/// Necesario para el flujo de Facebook (abrir el retorno por URL scheme)
/// y para que Crashlytics capture los crashes nativos.
final class AppDelegate: NSObject, UIApplicationDelegate {

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions:
                     [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        true
    }

    func application(_ app: UIApplication, open url: URL,
                     options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        SocialAuthManager.manejarURL(url)
    }
}

/// Muestra el storyboard completo como raíz de la app.
///
/// Envuelve el punto de entrada de `Main.storyboard` (el navegador del Login)
/// dentro de la escena SwiftUI, que solo aporta el ciclo de vida de la app.
struct RaizStoryboard: UIViewControllerRepresentable {

    func makeUIViewController(context: Context) -> UIViewController {
        ContextoUI.inicio()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
