import XCTest

/// Prueba de humo del flujo Storyboard: login real → segue al panel.
final class StoryboardFlujoUITests: XCTestCase {

    override func setUp() {
        continueAfterFailure = false
    }

    func testLoginLlevaAlPanel() {
        let app = XCUIApplication()
        app.launchArguments = ["-UIStoryboardPrincipal", "1"]
        app.launch()

        // El arranque pide permiso de notificaciones (UserNotifications).
        addUIInterruptionMonitor(withDescription: "Permisos del sistema") { alerta in
            for titulo in ["Permitir", "Allow"] where alerta.buttons[titulo].exists {
                alerta.buttons[titulo].tap()
                return true
            }
            return false
        }

        let correo = app.textFields["campoCorreo"]
        XCTAssertTrue(correo.waitForExistence(timeout: 20), "No cargó el Login del storyboard")

        // Dispara el monitor de permisos tocando fuera de los campos.
        app.tap()

        correo.tap()
        correo.typeText("recepcion@hotel.com")

        let clave = app.secureTextFields["campoPassword"]
        XCTAssertTrue(clave.waitForExistence(timeout: 5), "No existe el campo de contraseña")
        clave.tap()
        clave.typeText("Hotel2026")
        let escrito = (clave.value as? String) ?? ""
        XCTAssertTrue(escrito.allSatisfy { $0 == "•" } && escrito.count >= 6,
                      "La contraseña no se escribió (campo: '\(escrito)')")

        let entrar = app.buttons["botonEntrar"]
        XCTAssertTrue(entrar.isEnabled, "El botón quedó deshabilitado")
        entrar.tap()

        let panel = app.tabBars.buttons["Panel"]
        guard panel.waitForExistence(timeout: 90) else {
            adjuntarDiagnostico(app, nombre: "fallo-login")
            XCTFail("No apareció el Panel tras el login")
            return
        }

        XCTAssertTrue(app.tabBars.buttons["Reservas"].exists)
        XCTAssertTrue(app.tabBars.buttons["Perfil"].exists)

        panel.tap()
        adjuntarDiagnostico(app, nombre: "panel-storyboard")
    }

    private func adjuntarDiagnostico(_ app: XCUIApplication, nombre: String) {
        let captura = XCTAttachment(screenshot: app.screenshot())
        captura.name = nombre
        captura.lifetime = .keepAlways
        add(captura)
    }
}
