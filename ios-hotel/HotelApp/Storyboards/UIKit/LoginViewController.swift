import UIKit

/// Login diseñado en `Main.storyboard`.
///
/// Los outlets y la acción vienen del storyboard; aquí solo va la lógica:
/// validación del formulario, bloqueo progresivo y llamada al backend con el
/// mismo `SesionStore` que usa el resto de la app.
///
/// Los constraints (campo de correo, contraseña, botón, aviso de error) están
/// en el storyboard; el controlador no crea posiciones absolutas.
final class LoginViewController: UIViewController {

    // MARK: - Outlets (conectados en Main.storyboard)

    @IBOutlet private weak var tituloLabel: UILabel!
    @IBOutlet private weak var subtituloLabel: UILabel!
    @IBOutlet private weak var correoField: UITextField!
    @IBOutlet private weak var passwordField: UITextField!
    @IBOutlet private weak var recordarmeSwitch: UISwitch!
    @IBOutlet private weak var entrarButton: UIButton!
    @IBOutlet private weak var errorLabel: UILabel!
    @IBOutlet private weak var actividad: UIActivityIndicatorView!
    @IBOutlet private weak var crearCuentaButton: UIButton!

    private let sesion = ContextoUI.sesion

    /// Solo se permite entrar si el correo es válido y la clave tiene 6+.
    private var formularioValido: Bool {
        let correo = correoField.text ?? ""
        let clave = passwordField.text ?? ""
        return correo.contains("@") && correo.contains(".") && clave.count >= 6
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configurarEstilos()
        actualizarBoton()
        errorLabel.isHidden = true
        actividad.hidesWhenStopped = true

        // Identificadores estables para las pruebas de interfaz.
        correoField.accessibilityIdentifier = "campoCorreo"
        passwordField.accessibilityIdentifier = "campoPassword"
        entrarButton.accessibilityIdentifier = "botonEntrar"
        errorLabel.accessibilityIdentifier = "errorLogin"
        actividad.accessibilityIdentifier = "actividadLogin"

        correoField.text = CredencialesRecordadas.email
        recordarmeSwitch.isOn = CredencialesRecordadas.activo

        correoField.addTarget(self, action: #selector(campoCambio), for: .editingChanged)
        passwordField.addTarget(self, action: #selector(campoCambio), for: .editingChanged)

        // Botón de "ojo" para mostrar/ocultar la contraseña.
        let ojo = UIButton(type: .system)
        ojo.setImage(UIImage(systemName: "eye.slash"), for: .normal)
        ojo.tintColor = TemaUI.tintaSuave
        ojo.frame = CGRect(x: 0, y: 0, width: 34, height: 34)
        ojo.addTarget(self, action: #selector(alternarPassword), for: .touchUpInside)
        passwordField.rightView = ojo
        passwordField.rightViewMode = .always

        // Tocar fuera cierra el teclado.
        let toque = UITapGestureRecognizer(target: self, action: #selector(cerrarTeclado))
        toque.cancelsTouchesInView = false
        view.addGestureRecognizer(toque)
    }

    // MARK: - Estilos

    private func configurarEstilos() {
        view.backgroundColor = TemaUI.tintaFondo

        tituloLabel.textColor = TemaUI.tinta
        subtituloLabel.textColor = TemaUI.tintaSuave

        // Campos con relieve suave: borde redondeado + sombra tenue.
        [correoField, passwordField].forEach { campo in
            campo?.backgroundColor = .white
            campo?.layer.cornerRadius = 16
            campo?.layer.borderWidth = 1
            campo?.layer.borderColor = TemaUI.bordeClaro.cgColor
            campo?.layer.shadowColor = TemaUI.sombraAzul.cgColor
            campo?.layer.shadowOpacity = 0.22
            campo?.layer.shadowRadius = 10
            campo?.layer.shadowOffset = CGSize(width: 0, height: 6)
            campo?.layer.masksToBounds = false
        }

        entrarButton.backgroundColor = TemaUI.azulSuave
        entrarButton.layer.cornerRadius = 18
        entrarButton.tintColor = .white

        errorLabel.textColor = TemaUI.peligro
        errorLabel.numberOfLines = 0

        crearCuentaButton.setTitleColor(TemaUI.tintaSuave, for: .normal)
    }

    /// Habilita/deshabilita el botón según la validez del formulario.
    ///
    /// El botón se deja siempre pulsable: si falta algo se explica en el
    /// mensaje de error. Antes, un texto no detectado dejaba el botón muerto
    /// sin ninguna pista para el usuario.
    private func actualizarBoton() {
        entrarButton.isEnabled = !sesion.cargando
        entrarButton.alpha = formularioValido ? 1 : 0.55
    }

    @objc private func campoCambio() {
        errorLabel.isHidden = true
        actualizarBoton()
    }

    @objc private func alternarPassword(_ sender: UIButton) {
        passwordField.isSecureTextEntry.toggle()
        let icono = passwordField.isSecureTextEntry ? "eye.slash" : "eye"
        sender.setImage(UIImage(systemName: icono), for: .normal)
    }

    @objc private func cerrarTeclado() {
        view.endEditing(true)
    }

    // MARK: - Acciones

    /// Conectada al botón "Iniciar sesión" en el storyboard.
    @IBAction private func entrar(_ sender: UIButton) {
        cerrarTeclado()
        guard formularioValido else {
            mostrarError("Escribe un correo válido y una contraseña de al menos 6 caracteres.",
                         intentosRestantes: nil)
            return
        }

        let correo = (correoField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let clave = passwordField.text ?? ""

        setCargando(true)

        Task { @MainActor in
            let resultado = await sesion.iniciarSesion(email: correo, password: clave)
            setCargando(false)
            switch resultado {
            case .exito:
                if recordarmeSwitch.isOn {
                    CredencialesRecordadas.guardar(email: correo.lowercased())
                    CredencialesRecordadas.activo = true
                } else {
                    CredencialesRecordadas.olvidar()
                    CredencialesRecordadas.activo = false
                }
                // El contenedor raíz cambia del login al tablero del
                // storyboard (no se recrea la app ni el host de SwiftUI).
                ContextoUI.mostrarPanel()

            case .fallo(let mensaje, let restantes, _):
                mostrarError(mensaje, intentosRestantes: restantes)

            case .bloqueado(_, let mensaje):
                mostrarError(mensaje, intentosRestantes: nil)
            }
        }
    }

    /// Conectada al botón "Crear cuenta": abre la escena de registro con el
    /// segue "IrARegistro" declarado en el storyboard.
    @IBAction private func crearCuenta(_ sender: UIButton) {
        performSegue(withIdentifier: Segue.alRegistro, sender: self)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        super.prepare(for: segue, sender: nil)
        guard segue.identifier == Segue.alRegistro else { return }
        segue.destination.title = "Crear cuenta"
    }

    private func setCargando(_ cargando: Bool) {
        entrarButton.isEnabled = !cargando
        entrarButton.setTitle(cargando ? "Entrando..." : "Iniciar sesión", for: .normal)
        cargando ? actividad.startAnimating() : actividad.stopAnimating()
    }

    private func mostrarError(_ mensaje: String, intentosRestantes: Int?) {
        var texto = mensaje
        if let restantes = intentosRestantes, restantes > 0 {
            texto += "\nTe \(restantes == 1 ? "queda" : "quedan") \(restantes) intento\(restantes == 1 ? "" : "s") antes del bloqueo."
        }
        errorLabel.text = texto
        errorLabel.isHidden = false
    }
}
