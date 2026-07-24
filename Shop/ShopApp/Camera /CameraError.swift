import Foundation

enum CameraError: LocalizedError {
    
    case permissionDenied
    case cameraUnavailable
    case cannotCreateInput
    case cannotCreateOutput
    case captureFailed
    case sessionNotRunning
    
    var errorDescription: String? {
        switch self {
            
        case .permissionDenied:
            return "Camera permission denied."
        case .cameraUnavailable:
            return "Camera unavailable."
        case .cannotCreateInput:
            return "Cannot create camera input."
        case .cannotCreateOutput:
            return "Cannot create photo output."
        case .captureFailed:
            return "Failed to capture photo."
        case .sessionNotRunning:
            return "Camera session is not running."
        }
    }
}
