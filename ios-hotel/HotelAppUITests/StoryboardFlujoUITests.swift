import XCTest

/// Prueba de humo de la navegación del Storyboard.
///
/// Verifica que la app arranca en el login, entra al panel tras autenticarse
/// y que las secciones abren desde las escenas del storyboard.
final class StoryboardFlujoUITests: XCTestCase {

    override func setUp() {
        continueAfterFailure = false
    }

    func testLoginYSecciones() {
        let app = XCUIApplication()
        // Arranque limpio: sin token previo, el login es la primera pantalla.
        app.launchArguments = ["-UITestResetSesion", "1"]
        app.launch()

        // El arranque pide permiso de notificaciones.
        addUIInterruptionMonitor(withDescription: "Permisos del sistema") { alerta in
            for titulo in ["Permitir", "Allow"] where alerta.buttons[titulo].exists {
                alerta.buttons[titulo].tap()
                return true
            }
            return false
        }

        let correo = app.textFields["campoCorreo"]
        XCTAssertTrue(correo.waitForExistence(timeout: 20), "No cargó el Login del storyboard")

        app.tap() // dispara el monitor de permisos

        correo.tap()
        correo.typeText("recepcion@hotel.com")

        let clave = app.secureTextFields["campoPassword"]
        XCTAssertTrue(clave.waitForExistence(timeout: 5))
        clave.tap()
        clave.typeText("Hotel2026")

        let entrar = app.buttons["botonEntrar"]
        XCTAssertTrue(entrar.isEnabled, "El botón Iniciar sesión no es pulsable")
        entrar.tap()

        // Segue "IrAlPanel" → UITabBarController.
        let panel = app.tabBars.buttons["Panel"]
        XCTAssertTrue(panel.waitForExistence(timeout: 90), "No apareció el Panel")
        XCTAssertTrue(app.tabBars.buttons["Habitaciones"].exists,
                      "Falta la pestaña Habitaciones del rol operativo")
        XCTAssertTrue(app.tabBars.buttons["Tareas"].exists)
        XCTAssertTrue(app.tabBars.buttons["Perfil"].exists)
        adjuntar(app, nombre: "panel")

        // Sección abierta como escena del storyboard.
        app.tabBars.buttons["Habitaciones"].tap()
        XCTAssertTrue(app.staticTexts["Disponibles"].waitForExistence(timeout: 25),
                      "No abrió la escena Habitaciones")
        adjuntar(app, nombre: "habitaciones")

        // Logout desde Perfil vuelve al login.
        app.tabBars.buttons["Perfil"].tap()
        let salir = app.buttons.matching(identifier: "Cerrar sesión").firstMatch
        if salir.waitForExistence(timeout: 20) {
            salir.tap()
            // El segundo "Cerrar sesión" vive en el diálogo de confirmación.
            let confirmar = app.sheets.buttons["Cerrar sesión"]
            if confirmar.waitForExistence(timeout: 5) {
                confirmar.tap()
            } else {
                app.buttons.matching(identifier: "Cerrar sesión").lastMatch.tap()
            }
            XCTAssertTrue(correo.waitForExistence(timeout: 30),
                          "El logout no volvió al login")
        }
    }

    private func adjuntar(_ app: XCUIApplication, nombre: String) {
        let captura = XCTAttachment(screenshot: app.screenshot())
        captura.name = nombre
        captura.lifetime = .keepAlways
        add(captura)
    }
}
