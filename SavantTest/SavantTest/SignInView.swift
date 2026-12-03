
import SwiftUI

struct SignInView: View {
    
    @Environment(AuthViewModel.self) private var viewModel
    @State private var email = ""
    @State private var password = ""
    
    var body: some View {
        VStack(spacing: 16) {
            TextField("Email", text: $email).textFieldStyle(.roundedBorder)
                .autocapitalization(.none).keyboardType(.emailAddress)
            SecureField("Password", text: $password).textFieldStyle(.roundedBorder)
            Button("Sign In") {
                
                Task {
                    do { try await viewModel.signIn(email: email, password: password) } catch {
                        print(error)
                    }
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }

}
