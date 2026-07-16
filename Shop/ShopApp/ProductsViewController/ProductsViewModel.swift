import Foundation
import RxSwift
import RxCocoa

final class ProductsViewModel {
    
    //MARK: - Properties
    
    public let selectedFilter = BehaviorRelay<FilterType?>(value: nil)
    public let filteredProduct: Observable<[Product]>
    public let cartCount: BehaviorRelay<Int>
    
    private let allProduct = BehaviorRelay<[Product]>(value: [])
    private let bag = DisposeBag()
    
    //MARK: - Init
    
    init() {
        cartCount = BehaviorRelay<Int>(value: CoreDataManager.shared.totalCartCount())
        
        filteredProduct = Observable
            .combineLatest(
                allProduct,
                selectedFilter
            ) { products, filter -> [Product] in
                guard let filter = filter else { return products }
                
                return products.filter { product in
                    product.type.lowercased() == filter.rawValue
                }
            }
    }
    
    func loadProducts() {
        Task {
            do {
                let products = try await ApiManager.shared.fetchProducts()
                
                await MainActor.run {
                    self.allProduct.accept(products)
                }
            } catch {
                await MainActor.run {
                    print("Ошибка загрузки: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func addToCart(_ product: Product) {
        CoreDataManager.shared.addOrIncrement(product: product)
        refreshCartCount()
    }
    
    func decrementFromCart(_ product: Product) {
        CoreDataManager.shared.decrement(product: product)
        refreshCartCount()
    }
    
    func quantityInCart(for product: Product) -> Int {
        CoreDataManager.shared.quantityInCart(for: product)
    }
    
    func toggleFilter(_ filter: FilterType) {
        if selectedFilter.value == filter {
            selectedFilter.accept(nil)
        } else {
            selectedFilter.accept(filter)
        }
    }
    
    func refreshCartCount() {
        cartCount.accept(CoreDataManager.shared.totalCartCount())
    }
}


