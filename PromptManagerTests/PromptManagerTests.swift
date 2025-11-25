import XCTest
import CoreData
@testable import PromptManager

final class PromptManagerTests: XCTestCase {
    func makeStore() -> PromptStore {
        let pc = PersistenceController(inMemory: true)
        return PromptStore(context: pc.viewContext)
    }

    func testNameValidationMax50() throws {
        let store = makeStore()
        let long = String(repeating: "a", count: 60)
        store.create(name: long, content: "contenido")
        XCTAssertTrue(store.prompts.contains { $0.name.count <= 50 })
    }

    func testSearchFiltersByNameOrContent() throws {
        let store = makeStore()
        store.create(name: "Saludo", content: "Hola mundo")
        store.create(name: "Despedida", content: "Adiós")
        store.setSearch("Hola")
        XCTAssertEqual(store.prompts.count, 1)
        XCTAssertEqual(store.prompts.first?.name, "Saludo")
        store.setSearch("Adiós")
        XCTAssertEqual(store.prompts.count, 1)
    }
}
