import UIKit
import AVFoundation

final class CameraManager {
    
    //MARK: - Properties
    
    private let permission = CameraPermission()
    private let session = AVCaptureSession()
    private let photoOutput = AVCapturePhotoOutput()
    private let cameraQueue = DispatchQueue(label: "com.ShopApp.CameraManagerQueue")
    
    private var isConfigured = false
    private var photoProcessor: PhotoCaptureProcessor? ///Потом можно превратить в массив
    
    //MARK: - Public
    
    func start() async throws {
        try await permission.requestAccess() ///Разрешение на использование камеры
        
        try await withCheckedThrowingContinuation { continuation in ///Переводит completion на async/await
            
            cameraQueue.async {
                do {
                    try self.configureIfNeeded()
                    self.startSession()
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func stop() {
        cameraQueue.async {
            self.stopSession()
        }
    }
    
    func attachPreview(to previewView: CameraPreviewView) { ///Передает картинку от камеры, в сессию Preview
        previewView.session = session
    }
    
    func capturePhoto() async throws -> UIImage {
        guard session.isRunning else {
            throw CameraError.sessionNotRunning
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            
            cameraQueue.async {
                
                let settings = AVCapturePhotoSettings()
                
                let processor = PhotoCaptureProcessor(
                    continuation: continuation)
                
                self.photoProcessor = processor
                self.photoOutput.capturePhoto(
                    with: settings,
                    delegate: processor)
            }
        }
    }
}

//MARK: - Private

private extension CameraManager {
    
    func configureIfNeeded() throws {
        guard !isConfigured else { return }
        try configureSession()
        isConfigured = true
    }
    
    private func configureSession() throws {
        session.beginConfiguration()
        defer { session.commitConfiguration() }
        
        session.sessionPreset = .photo
        
        guard let captureDevice = AVCaptureDevice.default(
            .builtInWideAngleCamera,
            for: .video,
            position: .back
        ) else {
            throw CameraError.cameraUnavailable
        }
        
        do {
            let input = try AVCaptureDeviceInput(device: captureDevice)
            
            if session.canAddInput(input) {
                session.addInput(input)
            }
        } catch {
            throw CameraError.cannotCreateInput
        }
        
        guard session.canAddOutput(photoOutput) else {
            throw CameraError.cannotCreateOutput
        }
        session.addOutput(photoOutput)
    }
    
    private func startSession() {
        guard !session.isRunning else { return }
        session.startRunning()
    }
    
    private func stopSession() {
        guard session.isRunning else { return }
        session.stopRunning()
    }
}





