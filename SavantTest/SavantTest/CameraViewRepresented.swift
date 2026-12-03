
import AVFoundation
import UIKit

class CameraViewRepresented: UIView {
    
    private var preview: AVCaptureVideoPreviewLayer = {
        let layer = AVCaptureVideoPreviewLayer()
        layer.videoGravity = .resizeAspectFill
        return layer
    }()

    init(session: CameraSession) {
        super.init(frame: .zero)
        layer.addSublayer(preview)
        
        Task { @MainActor in preview.session = await session.session }
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        preview.frame = bounds
    }

}
