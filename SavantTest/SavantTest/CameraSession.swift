
import AVFoundation

actor CameraSession {
    
    private(set) var session = AVCaptureSession()
    private var initiated = false
    private var configured = false
    
    func resume() {
        configure()
        guard !session.isRunning else { return }
        session.startRunning()
    }
    
    func suspend() {
        guard configured, session.isRunning else { return }
        session.stopRunning()
    }
    
    private func configure() {
        guard !initiated, !configured else { return }
        initiated = true
        guard
            let camera = AVCaptureDevice.default(
                .builtInWideAngleCamera, for: .video, position: .back),
            let input = try? AVCaptureDeviceInput(device: camera), session.canAddInput(input)
        else { return }
        session.addInput(input)
        session.commitConfiguration()
        configured = true
    }

}
