
import SwiftUI

struct HomeView: View {
    
    @Environment(AuthViewModel.self) private var viewModel
    
    var body: some View {
        VStack(spacing: 8) {
            if let user = viewModel.user {
                Text("\(user.firstName) \(user.lastName)").font(.title)
                Text(user.email).font(.subheadline)
            } else {
                Text("No user authenticated")
            }
        }
    }

}
