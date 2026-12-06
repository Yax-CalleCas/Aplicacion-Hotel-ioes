import UIKit
import SwiftUI

/// Registro de usuario.
///
/// La pantalla es la vista SwiftUI `RegistroView`; el storyboard aporta el
/// `UINavigationController` y la segue desde el login ("IrARegistro").
final class RegistroViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = TemaUI.fondo

        let contenido = ContextoUI.hostear(NavigationStack { RegistroView() })
        addChild(contenido)
        contenido.view.frame = view.bounds
        contenido.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(contenido.view)
        contenido.didMove(toParent: self)
    }
}
