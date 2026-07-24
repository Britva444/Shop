import UIKit
import RxSwift
import RxCocoa

final class ScanViewModel {
    
    let image = BehaviorRelay<UIImage?>(value: nil)
    
    init(image: UIImage) {
        self.image.accept(image)
    }
    
    
}




