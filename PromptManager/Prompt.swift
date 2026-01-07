import CoreData
import Combine

@objc(Prompt)
public class Prompt: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var content: String
    @NSManaged public var createdAt: Date
    @NSManaged public var updatedAt: Date
    @NSManaged public var sortOrder: Int32
}

extension Prompt {
    static func fetchAllRequest(search: String? = nil) -> NSFetchRequest<Prompt> {
        let request = NSFetchRequest<Prompt>(entityName: "Prompt")
        request.fetchBatchSize = 50
        var predicates: [NSPredicate] = []
        if let s = search, !s.isEmpty {
            let nameP = NSPredicate(format: "name CONTAINS[cd] %@", s)
            let contentP = NSPredicate(format: "content CONTAINS[cd] %@", s)
            predicates.append(NSCompoundPredicate(orPredicateWithSubpredicates: [nameP, contentP]))
        }
        if !predicates.isEmpty { request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates) }
        request.sortDescriptors = [NSSortDescriptor(key: "sortOrder", ascending: true)]
        return request
    }
}

final class PromptStore: ObservableObject {
    static let shared = PromptStore()

    @Published var prompts: [Prompt] = []
    @Published var searchText: String = ""

    private let context: NSManagedObjectContext
    private var searchCancellable: AnyCancellable?

    init(context: NSManagedObjectContext = PersistenceController.shared.viewContext) {
        self.context = context
        fetch()
        NotificationCenter.default.addObserver(self, selector: #selector(contextChanged(_:)), name: .NSManagedObjectContextObjectsDidChange, object: context)
        
        searchCancellable = $searchText
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] _ in self?.fetch() }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func contextChanged(_ notification: Notification) { fetch() }

    func fetch() {
        do { prompts = try context.fetch(Prompt.fetchAllRequest(search: searchText)) } catch { print("Error de fetch: \(error)") }
    }

    func setSearch(_ text: String) { searchText = text }

    func create(name: String, content: String) {
        let p = Prompt(context: context)
        p.id = UUID()
        p.name = String(name.prefix(50))
        p.content = content
        let now = Date()
        p.createdAt = now
        p.updatedAt = now
        p.sortOrder = Int32((prompts.map { $0.sortOrder }.max() ?? -1) + 1)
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
    
    func move(from source: IndexSet, to destination: Int) {
        var reordered = prompts
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, prompt) in reordered.enumerated() {
            prompt.sortOrder = Int32(index)
        }
        PersistenceController.save(context: context)
    }
}
