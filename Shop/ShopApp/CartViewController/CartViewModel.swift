import Foundation
import RxSwift
import RxCocoa

final class CartViewModel {
    
    //MARK: - Properties
    
    let cartItems = BehaviorRelay<[GroceryBasket]>(value: [])
    let totalPrice: Observable<Double>
    
    //MARK: - Init
    
    init() {
        totalPrice = cartItems.map { items in
            items.reduce(0) { $0 + $1.totalPrice }
        }
    }
    
    func reloadItems() {
        let entities = CoreDataManager.shared.fetchCartItem()
        
        let baskets = entities.compactMap { entity -> GroceryBasket? in
            guard let title = entity.title else { return nil }
            
            let products = Product(
                title: title,
                type: "",
                description: "",
                filename: entity.filename ?? "",
                price: entity.price
            )
            return GroceryBasket(product: products, quantity: Int(entity.quantity))
        }
        cartItems.accept(baskets)
    }
    
    func addToCart(_ product: Product) {
        CoreDataManager.shared.addOrIncrement(product: product)
        reloadItems()
    }
    
    func decrementFromCart(_ product: Product) {
        CoreDataManager.shared.decrement(product: product)
        reloadItems()
    }
    
    func remove(_ product: Product) {
        CoreDataManager.shared.remove(product: product)
        reloadItems()
    }
}
