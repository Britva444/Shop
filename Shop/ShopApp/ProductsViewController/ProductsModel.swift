import Foundation

struct Product: Decodable {
    let title: String
    let type: String
    let description: String
    let filename: String
    let price: Double
}

enum FilterType: String, CaseIterable {
    case fruit
    case meat
    case bakery
    case vegetable
}

struct GroceryBasket {
    let product: Product
    var quantity: Int
}

extension GroceryBasket {
    var totalPrice: Double {
        Double(quantity) * product.price
    }
}


