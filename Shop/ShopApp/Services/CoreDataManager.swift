
import UIKit
import CoreData

final class CoreDataManager {
    
    static let shared = CoreDataManager()
    private init() {}
    
    //MARK: - Conteiner
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "ShopModel")
        container.loadPersistentStores { (_, error) in
            if let error = error {
                fatalError("CoreData error: \(error)")
            }
        }
        return container
    }()
    
    //MARK: - Context
    
    var context: NSManagedObjectContext {
        persistentContainer.viewContext
    }
    
    func saveContext() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("CoreData save error: \((error as NSError).userInfo)")
        }
    }
    
    //MARK: - Fetch
    
    func fetchCartItem() -> [ProductEntity] {
        let request = NSFetchRequest<ProductEntity>(entityName: "ProductEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]
        return (try? context.fetch(request)) ?? []
    }
    
    //MARK: - Add/Increment
    
    func addOrIncrement(product: Product) {
        let items = fetchCartItem()
        if let existing = items.first(where: { $0.title == product.title }) {
            existing.quantity += 1
        } else {
            let item = ProductEntity(context: context)
            item.title = product.title
            item.price = product.price
            item.filename = product.filename
            item.quantity = 1
        }
        saveContext()
        
    }
    
    //MARK: - Decrement
    
    func decrement(product: Product) {
        let items = fetchCartItem()
        guard let existing = items.first(where: { $0.title == product.title }) else { return }
        if existing.quantity <= 1 {
            context.delete(existing)
        } else {
            existing.quantity -= 1
        }
        saveContext()
    }
    
    //MARK: - Remove
    
    func remove(product: Product) {
        let items = fetchCartItem()
        guard let existing = items.first(where: { $0.title == product.title }) else { return }
        context.delete(existing)
        saveContext()
    }
    
    //MARK: - CartCount
    
    func quantityInCart(for product: Product) -> Int {
        Int(fetchCartItem().first(where: { $0.title == product.title })?.quantity ?? 0)
    }
    
    func totalCartCount() -> Int {
        fetchCartItem().reduce(0) { $0 + Int($1.quantity) }
    }
}




