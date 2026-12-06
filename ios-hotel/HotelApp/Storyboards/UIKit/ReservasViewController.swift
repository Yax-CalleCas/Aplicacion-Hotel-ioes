import UIKit

/// Tabla de reservas diseñada en el storyboard.
///
/// La celda (`celdaReserva`, estilo subtitle) y sus constraints vienen del
/// Interface Builder; aquí solo se alimenta con los datos del `ReservaStore`
/// (que a su vez cachea en Core Data, así que funciona sin red).
final class ReservasViewController: UIViewController {

    @IBOutlet private weak var tituloLabel: UILabel!
    @IBOutlet private weak var subtituloLabel: UILabel!
    @IBOutlet private weak var tabla: UITableView!

    private let reservas = ContextoUI.reservas
    private let sesion = ContextoUI.sesion

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = TemaUI.fondo

        tituloLabel.textColor = TemaUI.texto
        subtituloLabel.textColor = TemaUI.textoSecundario

        tabla.dataSource = self
        tabla.refreshControl = UIRefreshControl()
        tabla.refreshControl?.addTarget(self, action: #selector(recargar), for: .valueChanged)

        Task { await cargar() }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tabla.reloadData()
    }

    @objc private func recargar() {
        Task { await cargar() }
    }

    private func cargar() async {
        await reservas.cargar()
        subtituloLabel.text = reservas.desdeCache
            ? "Sin conexión · mostrando datos guardados"
            : "Desliza para actualizar"
        tabla.reloadData()
        tabla.refreshControl?.endRefreshing()
    }
}

extension ReservasViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        reservas.reservas.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let celda = tableView.dequeueReusableCell(withIdentifier: "celdaReserva", for: indexPath)
        let reserva = reservas.reservas[indexPath.row]

        celda.textLabel?.text = "\(reserva.codigo) · \(reserva.estado)"
        celda.textLabel?.textColor = TemaUI.texto

        let telefono = reserva.huespedTelefono.map { " · \($0)" } ?? ""
        celda.detailTextLabel?.text =
            "\(reserva.huespedNombre)\(telefono)\n\(reserva.checkIn) → \(reserva.checkOut)"
        celda.detailTextLabel?.numberOfLines = 2
        celda.detailTextLabel?.textColor = TemaUI.textoSecundario

        return celda
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        reservas.reservas.isEmpty ? nil : "\(reservas.reservas.count) reserva(s)"
    }
}
