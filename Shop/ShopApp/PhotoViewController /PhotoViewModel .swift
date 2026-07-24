import UIKit
import RxSwift
import RxCocoa

final class PhotoViewModel {
    
    //MARK: - Properties
    
    let capturedImage = BehaviorRelay<UIImage?>(value: nil)
    private let camera = CameraManager()
    
    //MARK: - WorkCamera
    
    func startCamera() async {
        do {
            try await camera.start()
        } catch {
            print("Camera start error:", error.localizedDescription)
        }
    }
    
    func attachPreview(to previewView: CameraPreviewView) {
        camera.attachPreview(to: previewView)
    }
    
    func capturePhoto() {
        Task {
            do {
                let image = try await camera.capturePhoto()
                await MainActor.run {
                    self.capturedImage.accept(image)
                }
                
            } catch {
                print("Capture error", error.localizedDescription)
            }
        }
    }
    
    func stopCamera() {
        camera.stop()
    }
}





