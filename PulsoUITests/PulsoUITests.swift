import XCTest

final class PulsoUITests: XCTestCase {
    private let testName = "Profesor Prueba"
    private let testEmail = "prueba.pulso@example.com"
    private let testPassword = "Pulso2026"
    private let dismissTitles = ["Not Now", "Not now", "Ahora no", "No ahora", "Never for This App", "Nunca para esta app", "Cancel", "Cancelar", "OK", "Aceptar"]

    override func setUpWithError() throws {
        continueAfterFailure = false
        addUIInterruptionMonitor(withDescription: "Avisos del sistema") { [dismissTitles] alert in
            for title in dismissTitles where alert.buttons[title].exists {
                alert.buttons[title].tap()
                return true
            }
            return false
        }
    }

    func testRecorridoCompletoConAnuncios() throws {
        let app = XCUIApplication()
        app.launch()

        let registerLink = app.buttons["login.register"]
        XCTAssertTrue(registerLink.waitForExistence(timeout: 30), "No apareció la pantalla de inicio de sesión")
        capture("01_inicio_sesion")

        app.buttons["login.forgot"].tap()
        XCTAssertTrue(app.textFields["forgot.email"].waitForExistence(timeout: 10))
        capture("02_recuperar_contrasena")
        app.navigationBars.buttons.element(boundBy: 0).tap()

        XCTAssertTrue(registerLink.waitForExistence(timeout: 10))
        registerLink.tap()

        let nameField = app.textFields["register.name"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 10))
        app.buttons["register.submit"].tap()
        capture("03_registro_validaciones")

        type(testName, into: nameField)
        type(testEmail, into: app.textFields["register.email"])
        typeSecret(testPassword, identifier: "register.password", app: app)
        typeSecret(testPassword, identifier: "register.confirm", app: app)
        capture("04_registro")
        app.buttons["register.submit"].tap()

        let greeting = app.staticTexts["dashboard.greeting"]
        if !waitForGreeting(greeting, app: app, timeout: 60) {
            logVisibleTexts(app, context: "Después de registrar")
            capture("04b_resultado_registro")
            let loginEmail = app.textFields["login.email"]
            let backToLogin = app.buttons["register.login"]
            if backToLogin.waitForExistence(timeout: 10) {
                backToLogin.tap()
            } else {
                app.navigationBars.buttons.element(boundBy: 0).tap()
            }
            XCTAssertTrue(loginEmail.waitForExistence(timeout: 30), "No se pudo volver al inicio de sesión")
            type(testEmail, into: loginEmail)
            typeSecret(testPassword, identifier: "login.password", app: app)
            capture("04c_inicio_sesion_cuenta_prueba")
            app.buttons["login.submit"].tap()
            if !waitForGreeting(greeting, app: app, timeout: 60) {
                logVisibleTexts(app, context: "Después de iniciar sesión")
                capture("04d_resultado_inicio_sesion")
                XCTFail("No se pudo entrar al Dashboard con la cuenta de prueba")
                return
            }
        }
        waitForAd()
        capture("05_dashboard_anuncio")

        let addButton = app.buttons["dashboard.add"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 30), "No apareció el botón Registrar")
        addButton.tap()
        let distanceField = app.textFields["add.distance"]
        XCTAssertTrue(distanceField.waitForExistence(timeout: 10))
        type("5", into: distanceField)
        type("31", into: app.textFields["add.minutes"])
        capture("06_registrar_carrera")
        let saveButton = app.buttons["add.save"]
        if saveButton.waitForExistence(timeout: 10) {
            saveButton.tap()
        } else {
            app.buttons["Guardar"].firstMatch.tap()
        }
        if !distanceField.waitForNonExistence(timeout: 30) {
            logVisibleTexts(app, context: "Después de guardar carrera")
            capture("06b_resultado_guardar")
            XCTFail("No se cerró el formulario al guardar")
            return
        }

        openTab("Actividades", app: app)
        let row = app.descendants(matching: .any).matching(identifier: "activity.row").firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 30), "La actividad no apareció en la lista")
        waitForAd()
        capture("07_actividades_anuncio")

        row.tap()
        XCTAssertTrue(app.staticTexts["detail.title"].waitForExistence(timeout: 15), "No se abrió el detalle")
        waitForAd()
        capture("08_detalle_anuncio")

        openTab("Perfil", app: app)
        XCTAssertTrue(app.staticTexts["profile.name"].waitForExistence(timeout: 15), "No se abrió el perfil")
        waitForAd()
        capture("09_perfil_anuncio")
    }

    private func type(_ text: String, into field: XCUIElement) {
        XCTAssertTrue(field.waitForExistence(timeout: 10), "No existe el campo \(field.identifier)")
        field.tap()
        if !hasKeyboardFocus(field) {
            dismissSystemPrompts()
            field.tap()
        }
        field.typeText(text)
    }

    private func openTab(_ name: String, app: XCUIApplication) {
        let tab = app.tabBars.buttons[name]
        if tab.waitForExistence(timeout: 10) {
            tab.tap()
        } else {
            app.buttons[name].firstMatch.tap()
        }
    }

    private func typeSecret(_ text: String, identifier: String, app: XCUIApplication) {
        let toggle = app.buttons["\(identifier).toggle"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 10), "No existe el botón para mostrar \(identifier)")
        toggle.tap()
        type(text, into: app.textFields[identifier])
    }

    private func hasKeyboardFocus(_ field: XCUIElement) -> Bool {
        (field.value(forKey: "hasKeyboardFocus") as? Bool) ?? false
    }

    private func waitForGreeting(_ greeting: XCUIElement, app: XCUIApplication, timeout: TimeInterval) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if greeting.waitForExistence(timeout: 5) { return true }
            dismissSystemPrompts()
        }
        return greeting.exists
    }

    private func dismissSystemPrompts() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for title in dismissTitles {
            let button = springboard.buttons[title]
            if button.exists {
                print("Cerrando aviso del sistema: \(title)")
                button.tap()
                return
            }
        }
    }

    private func logVisibleTexts(_ app: XCUIApplication, context: String) {
        let labels = app.staticTexts.allElementsBoundByIndex.map(\.label).filter { !$0.isEmpty }
        print("[\(context)] Textos en pantalla: \(labels.joined(separator: " | "))")
        let springboardLabels = XCUIApplication(bundleIdentifier: "com.apple.springboard")
            .alerts.allElementsBoundByIndex.map(\.label)
        if !springboardLabels.isEmpty {
            print("[\(context)] Alertas del sistema: \(springboardLabels.joined(separator: " | "))")
        }
    }

    private func waitForAd() {
        Thread.sleep(forTimeInterval: 8)
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
