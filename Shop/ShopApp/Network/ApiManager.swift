
import UIKit

final class ApiManager {
    
    static let shared = ApiManager()
    private init() {}
    
    func fetchProducts() async throws -> [Product] {
        
        guard let url = URL(string: "https://raw.githubusercontent.com/wedeploy-examples/supermarket-web-example/master/products.json") else {
            throw URLError(.badURL)
        }
        
        let (data,response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        
        let products = try JSONDecoder().decode([Product].self, from: data)
        
        return products
    }
}


