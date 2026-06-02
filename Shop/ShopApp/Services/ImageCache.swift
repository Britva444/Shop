import UIKit

final class ImageCache {
    
    static let shared = ImageCache()
    private init() {}
    
    private let cache = NSCache<NSString, UIImage>()
    
    func image(for key: String) -> UIImage? {
        cache.object(forKey: key as NSString)
    }
    
    func save(_ image: UIImage, for key: String) {
        cache.setObject(image, forKey: key as NSString)
    }
}

