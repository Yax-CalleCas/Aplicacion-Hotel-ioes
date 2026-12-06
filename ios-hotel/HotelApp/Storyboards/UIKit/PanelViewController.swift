import UIKit

/// Panel de operación diseñado en el storyboard.
///
/// Muestra los KPIs del backend (`/reportes/dashboard`) usando el mismo
/// `OperacionStore` que comparte con SwiftUI: los datos que se cargan aquí
/// quedan disponibles para el resto de la app y viceversa.
final class PanelViewController: UIViewController {

    @IBOutlet private weak var nombreLabel: UILabel!
    @IBOutlet private weak var cargoLabel: UILabel!
    @IBOutlet private weak var ocupacionLabel: UILabel!
    @IBOutlet private weak var ocupadasLabel: UILabel!
    @IBOutlet private weak var llegadasLabel: UILabel!
    @IBOutlet private weak var salidasLabel: UILabel!
    @IBOutlet private weak var ingresosLabel: UILabel!
    @IBOutlet private weak var actividad: UIActivityIndicatorView!

    private let sesion = ContextoUI.sesion
    private let operacion = ContextoUI.operacion
    private let sedeActiva = ContextoUI.sedeActiva

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = TemaUI.fondo
        configurarCabecera()
        actividad.hidesWhenStopped = true
        Task { await cargar() }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        nombreLabel.text = sesion.usuario?.nombre ?? "Panel"
        Task { await cargar() }
    }

    private func configurarCabecera() {
        nombreLabel.textColor = TemaUI.texto
        cargoLabel.textColor = TemaUI.textoSecundario
        ocupacionLabel.textColor = TemaUI.azul
        ingresosLabel.textColor = TemaUI.texto
        [ocupadasLabel, llegadasLabel, salidasLabel].forEach { $0?.textColor = TemaUI.texto }
        view.subviews.compactMap { $0 as? UIButton }.forEach { boton in
            boton.setTitleColor(TemaUI.azulSuave, for: .normal)
        }
    }

    private func cargar() async {
        guard let usuario = sesion.usuario else { return }

        cargoLabel.text = "\(usuario.nombresRol.first ?? "USUARIO") · \(sedeActiva.efectiva(para: usuario)?.nombre ?? "Sin sede")"

        actividad.startAnimating()
        await operacion.cargarDashboard(sedeId: sedeActiva.idEfectivo(para: usuario))
        actividad.stopAnimating()

        guard let panel = operacion.dashboard else {
            ocupacionLabel.text = "—"
            return
        }

        ocupacionLabel.text = String(format: "%.0f%%", panel.porcentajeOcupacion)
        ocupadasLabel.text = "\(panel.habitacionesOcupadas)"
        llegadasLabel.text = "\(panel.llegadasHoy)"
        salidasLabel.text = "\(panel.salidasHoy)"
        ingresosLabel.text = "Ingresos del mes: \(Tema.soles(panel.ingresosMes))"
    }
}
