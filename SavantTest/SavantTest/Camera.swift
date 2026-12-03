
import Observation

@Observable class Camera {
    
    private(set) var session = CameraSession()
    private var pending = false
    private var active = false
    
    func update(_ update: Bool) {
        guard !pending else { return }
        pending = true
        active = update
        
        Task {
            if active { await session.resume() } else { await session.suspend() }
            pending = false
        }
    }

}
