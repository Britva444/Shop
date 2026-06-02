import UIKit

final class ImageLoader {
    
    static let shared = ImageLoader()
    private init(){}
    
    let baseURL = "https://raw.githubusercontent.com/wedeploy-examples/supermarket-web-example/master/ui/assets/images/"
    
    func load(filename: String) async throws -> UIImage {
        let urlString = baseURL + filename
        
        if let cached = ImageCache.shared.image(for: urlString) {
            return cached
        }
        
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        try Task.checkCancellation()
        
        guard let image = UIImage(data: data) else {
            throw URLError(.cannotDecodeContentData)
        }
        
        ImageCache.shared.save(image, for: urlString)
        
        return image
        
    }
}


