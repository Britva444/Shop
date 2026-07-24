import UIKit
import AVFoundation

final class CameraPreviewView: UIView {
    
    override class var layerClass: AnyClass { ///Переопределили лейер вьюхи
        AVCaptureVideoPreviewLayer.self
    }
    
    private var previewLayer: AVCaptureVideoPreviewLayer {
        guard let layer = layer as? AVCaptureVideoPreviewLayer else {
            fatalError("Expected AVCaptureVideoPreviewLayer")
        }
        return layer
    }
    
    var session: AVCaptureSession? {
        get {
            previewLayer.session
        }
        set {
            previewLayer.session = newValue
        }
    }
    
    //MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        configure()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    //MARK: - Configure
    
    private func configure() {
        previewLayer.videoGravity = .resizeAspectFill
    }
}



