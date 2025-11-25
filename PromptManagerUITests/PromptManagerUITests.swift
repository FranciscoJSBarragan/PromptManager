import XCTest

final class PromptManagerUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testCreatePromptThroughManagerWindow() {
        let app = XCUIApplication()
        app.launchArguments.append("--ui-tests-open-manager")
        app.launch()

        let nameField = app.textFields["nameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.click()
        nameField.typeText("Prueba UI")

        let contentEditor = app.textViews["contentEditor"]
        XCTAssertTrue(contentEditor.waitForExistence(timeout: 5))
        contentEditor.click()
        contentEditor.typeText("Contenido de prueba")

        let saveButton = app.buttons["Guardar"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))
        saveButton.click()

        // Verificar que el prompt aparece en la lista
        let list = app.outlines["promptList"].firstMatch
        XCTAssertTrue(list.waitForExistence(timeout: 5))
    }
}

