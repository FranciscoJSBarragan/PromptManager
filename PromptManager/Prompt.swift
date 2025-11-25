import CoreData

@objc(Prompt)
public class Prompt: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var content: String
    @NSManaged public var createdAt: Date
    @NSManaged public var updatedAt: Date
}

extension Prompt {
    static func fetchAllRequest(search: String? = nil) -> NSFetchRequest<Prompt> {
        let request = NSFetchRequest<Prompt>(entityName: "Prompt")
        request.fetchBatchSize = 50
        var predicates: [NSPredicate] = []
        if let s = search, !s.isEmpty {
            let like = "*\(s)*"
            let nameP = NSPredicate(format: "name CONTAINS[cd] %@", s)
            let contentP = NSPredicate(format: "content CONTAINS[cd] %@", s)
            predicates.append(NSCompoundPredicate(orPredicateWithSubpredicates: [nameP, contentP]))
        }
        if !predicates.isEmpty { request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates) }
        request.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true, selector: #selector(NSString.localizedCaseInsensitiveCompare(_:)))]
        return request
    }
}

final class PromptStore: ObservableObject {
    static let shared = PromptStore()

    @Published var prompts: [Prompt] = []
    @Published var searchText: String = ""

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext = PersistenceController.shared.viewContext) {
        self.context = context
        fetch()
        NotificationCenter.default.addObserver(self, selector: #selector(contextChanged(_:)), name: .NSManagedObjectContextObjectsDidChange, object: context)
    }

    @objc private func contextChanged(_ notification: Notification) { fetch() }

    func fetch() {
        do { prompts = try context.fetch(Prompt.fetchAllRequest(search: searchText)) } catch { print("Error de fetch: \(error)") }
    }

    func setSearch(_ text: String) { searchText = text; fetch() }

    func create(name: String, content: String) {
        let p = Prompt(context: context)
        p.id = UUID()
        p.name = String(name.prefix(50))
        p.content = content
        let now = Date()
        p.createdAt = now
        p.updatedAt = now
        PersistenceController.save(context: context)
    }

    func update(_ prompt: Prompt, name: String, content: String) {
        prompt.name = String(name.prefix(50))
        prompt.content = content
        prompt.updatedAt = Date()
        PersistenceController.save(context: context)
    }

    func delete(_ prompt: Prompt) {
        context.delete(prompt)
        PersistenceController.save(context: context)
    }
}
