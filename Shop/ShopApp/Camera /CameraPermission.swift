import AVFoundation

///Добавить ключи в info.plist иначе крашнет
final class CameraPermission {
    
    func requestAccess() async throws {
        let cameraStatus = AVCaptureDevice.authorizationStatus(for: .video)
        
        switch cameraStatus {
        case .authorized:
            return
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            guard granted else {
                throw CameraError.permissionDenied
            }
        case .denied, .restricted:
            throw CameraError.permissionDenied
            
        @unknown default:
            throw CameraError.permissionDenied
        }
    }
}
