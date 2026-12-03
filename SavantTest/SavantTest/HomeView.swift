
import SwiftUI

struct HomeView: View {
    
    @Environment(AuthViewModel.self) private var viewModel
    @State private var camera = Camera()
    
    var body: some View {
        ZStack {
            CameraView(session: camera.session).ignoresSafeArea()
            VStack(spacing: 8) {
                if let user = viewModel.user {
                    Text("\(user.firstName) \(user.lastName)").font(.title).fontWeight(.bold)
                        .foregroundColor(.white)
                    Text(user.email).font(.subheadline).foregroundColor(.white)
                } else {
                    Text("No user authenticated").foregroundColor(.white)
                }
            }
        }
        .onAppear { camera.update(true) }.onDisappear { camera.update(false) }
    }

}
