import UIKit
import AVFoundation

final class PhotoCaptureProcessor: NSObject {
    
    private var continuation: CheckedContinuation<UIImage, Error> /// Позволяет адаптировать работу с легаси методами(в нашем случае протокол в расширении)
    
    init(continuation: CheckedContinuation<UIImage, Error>) {
        self.continuation = continuation
    }
}

extension PhotoCaptureProcessor: AVCapturePhotoCaptureDelegate {
    
    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?) {
                        
            if let error {
                continuation.resume(throwing: error)
                return
            }
            
            guard let data = photo.fileDataRepresentation(),
                  let image = UIImage(data: data)
            else {
                continuation.resume(throwing: CameraError.captureFailed)
                return
            }
            
            continuation.resume(returning: image)
        }
}
