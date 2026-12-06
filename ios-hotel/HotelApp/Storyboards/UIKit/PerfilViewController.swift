import UIKit

/// Perfil diseñado en el storyboard.
///
/// Muestra la cuenta del usuario autenticado y permite cerrar sesión con el
/// mismo `SesionStore` de la app (purgando Keychain y Core Data).
final class PerfilViewController: UIViewController {

    @IBOutlet private weak var avatarLabel: UILabel!
    @IBOutlet private weak var nombreLabel: UILabel!
    @IBOutlet private weak var emailLabel: UILabel!
    @IBOutlet private weak var rolLabel: UILabel!
    @IBOutlet private weak var sedeLabel: UILabel!
    @IBOutlet private weak var salirButton: UIButton!

    private let sesion = ContextoUI.sesion

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = TemaUI.fondo
        configurarEstilos()
        aplicarDatos()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        aplicarDatos()
    }

    private func configurarEstilos() {
        nombreLabel.textColor = TemaUI.texto
        emailLabel.textColor = TemaUI.textoSecundario
        sedeLabel.textColor = TemaUI.textoSecundario
        rolLabel.textColor = TemaUI.azul

        // Avatar circular con degradado simulado por color plano de marca.
        avatarLabel.textColor = .white
        avatarLabel.backgroundColor = TemaUI.azul
        avatarLabel.clipsToBounds = true
        avatarLabel.layer.cornerRadius = 44

        salirButton.setTitleColor(TemaUI.peligro, for: .normal)
        salirButton.backgroundColor = TemaUI.peligro.withAlphaComponent(0.08)
        salirButton.layer.cornerRadius = 12
    }

    private func aplicarDatos() {
        guard let usuario = sesion.usuario else {
            nombreLabel.text = "Sin sesión"
            return
        }

        avatarLabel.text = usuario.iniciales.isEmpty ? "?" : usuario.iniciales
        nombreLabel.text = usuario.nombre
        emailLabel.text = usuario.email
        rolLabel.text = usuario.nombresRol.first ?? "USUARIO"
        sedeLabel.text = usuario.sedePrincipal?.nombre ?? "Sin sede asignada"
    }

    /// Conectada al botón "Cerrar sesión" del storyboard.
    @IBAction private func cerrarSesion(_ sender: UIButton) {
        // En iPhone se muestra como hoja inferior; en iPad, como alerta
        // (una action sheet sin popover crashea en iPad).
        let estilo: UIAlertController.Style =
            traitCollection.userInterfaceIdiom == .pad ? .alert : .actionSheet

        let alerta = UIAlertController(
            title: "¿Cerrar sesión?",
            message: "Se borrarán el token y las reservas guardadas en este dispositivo.",
            preferredStyle: estilo)

        alerta.addAction(UIAlertAction(title: "Cerrar sesión", style: .destructive) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                // `cerrarSesion()` publica `sesionTerminada`; `ContextoUI`
                // escucha y cambia el hijo de la raíz al login. No se toca
                // `window.rootViewController` (rompe el host de SwiftUI).
                await self.sesion.cerrarSesion()
            }
        })
        alerta.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        present(alerta, animated: true)
    }
}
