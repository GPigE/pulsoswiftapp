import XCTest

final class PulsoUITests: XCTestCase {
    private let testName = "Profesor Prueba"
    private let testEmail = "prueba.pulso@example.com"
    private let testPassword = "Pulso2026"

    override func setUpWithError() throws {
        continueAfterFailure = false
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

        nameField.tap()
        nameField.typeText(testName)
        let emailField = app.textFields["register.email"]
        emailField.tap()
        emailField.typeText(testEmail)
        let passwordField = app.secureTextFields["register.password"]
        passwordField.tap()
        passwordField.typeText(testPassword)
        let confirmField = app.secureTextFields["register.confirm"]
        confirmField.tap()
        confirmField.typeText(testPassword)
        capture("04_registro")
        confirmField.typeText("\n")

        let greeting = app.staticTexts["dashboard.greeting"]
        if !greeting.waitForExistence(timeout: 45) {
            capture("04b_registro_correo_duplicado")
            app.navigationBars.buttons.element(boundBy: 0).tap()
            let loginEmail = app.textFields["login.email"]
            XCTAssertTrue(loginEmail.waitForExistence(timeout: 10))
            loginEmail.tap()
            loginEmail.typeText(testEmail)
            let loginPassword = app.secureTextFields["login.password"]
            loginPassword.tap()
            loginPassword.typeText(testPassword + "\n")
            XCTAssertTrue(greeting.waitForExistence(timeout: 45), "No se pudo iniciar sesión con la cuenta de prueba")
        }
        waitForAd()
        capture("05_dashboard_anuncio")

        app.buttons["dashboard.add"].tap()
        let distanceField = app.textFields["add.distance"]
        XCTAssertTrue(distanceField.waitForExistence(timeout: 10))
        distanceField.tap()
        distanceField.typeText("5")
        let minutesField = app.textFields["add.minutes"]
        minutesField.tap()
        minutesField.typeText("31")
        capture("06_registrar_carrera")
        app.buttons["add.save"].tap()
        XCTAssertTrue(distanceField.waitForNonExistence(timeout: 30), "No se cerró el formulario al guardar")

        app.tabBars.buttons["Actividades"].tap()
        let row = app.descendants(matching: .any).matching(identifier: "activity.row").firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 30), "La actividad no apareció en la lista")
        waitForAd()
        capture("07_actividades_anuncio")

        row.tap()
        XCTAssertTrue(app.staticTexts["detail.title"].waitForExistence(timeout: 10))
        waitForAd()
        capture("08_detalle_anuncio")

        app.tabBars.buttons["Perfil"].tap()
        XCTAssertTrue(app.staticTexts["profile.name"].waitForExistence(timeout: 10))
        waitForAd()
        capture("09_perfil_anuncio")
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
