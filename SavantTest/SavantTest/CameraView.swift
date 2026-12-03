
import AVFoundation
import SwiftUI

struct CameraView: UIViewRepresentable {
    
    let session: CameraSession
    
    func makeUIView(context: Context) -> CameraViewRepresented {
        CameraViewRepresented(session: session)
    }
    
    func updateUIView(_ uiView: CameraViewRepresented, context: Context) {}

}
