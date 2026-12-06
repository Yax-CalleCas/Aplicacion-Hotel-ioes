import UIKit

/// `UITabBarController` del storyboard.
///
/// Las escenas de las pestañas están declaradas en `Main.storyboard`. Según el
/// rol del usuario se muestran las que le corresponden y cada una se abre
/// dentro de su propio `UINavigationController`:
///
/// - Cliente: Reservar, Mis reservas, Perfil (+ Servicio y Mis pedidos si
///   tiene una estancia en curso).
/// - Operación: Panel, Habitaciones, Tareas y Perfil.
final class PanelPrincipalController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = TemaUI.fondo
        configurarSegunRol()
    }

    private func configurarSegunRol() {
        let usuario = ContextoUI.sesion.usuario
        let operador = usuario?.puedeOperar == true || usuario?.esHousekeeping == true
        let cliente = usuario?.esCliente == true

        if operador {
            setViewControllers([
                navegador(.panel),
                navegador(.habitaciones),
                navegador(.tareas),
                navegador(.perfil)
            ], animated: false)
        } else if cliente {
            var pestañas = [navegador(.buscar), navegador(.misReservas)]
            if ContextoUI.servicio.puedePedir {
                pestañas.append(navegador(.servicioHabitacion))
                pestañas.append(navegador(.misSolicitudes))
            }
            pestañas.append(navegador(.perfil))
            setViewControllers(pestañas, animated: false)
        }
        // Sin rol reconocido se conservan las pestañas declaradas por defecto
        // en el storyboard (Panel, Reservas, Perfil).
    }

    private func navegador(_ modulo: Modulo) -> UINavigationController {
        let navegador = UINavigationController(rootViewController: ContextoUI.pantalla(modulo))
        navegador.navigationBar.prefersLargeTitles = false
        navegador.tabBarItem = UITabBarItem(
            title: modulo.titulo,
            image: UIImage(systemName: modulo.icono),
            tag: Modulo.allCases.firstIndex(of: modulo) ?? 0)
        return navegador
    }
}
