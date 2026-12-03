
import Foundation
import Observation

@Observable class AuthViewModel {
    
    private(set) var user: User? = nil
    var isAuthenticated: Bool { user != nil }
    
    func signIn(email: String, password: String) async throws(RequestError) {
        let request = SignInRequest(email: email, password: password)
        let response = try await request.result()
        user = response.user
    }

}
