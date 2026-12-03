
import SwiftUI

@main struct MyApp: App {
    
    @State private var authViewModel = AuthViewModel()
    
    var body: some Scene {
        WindowGroup {
            Group { if authViewModel.isAuthenticated { HomeView() } else { SignInView() } }
                .environment(authViewModel)
        }
    }

}
