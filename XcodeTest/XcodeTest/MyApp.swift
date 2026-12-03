import SwiftUI
import Foundation
import Combine
import AVFoundation

// MARK: - Models

struct User: Codable {
    let token: String
    let user: UserData
}

struct UserData: Codable {
    let firstName: String
    let email: String
}

struct SignInRequest: Codable {
    let email: String
    let password: String
}

// MARK: - Auth Service

class AuthService: ObservableObject {
    @Published var signedInUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?

    func signIn(email: String, password: String) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }

        guard let url = URL(string: "https://savanthq.ai/api/sign-in") else {
            await MainActor.run {
                isLoading = false
                errorMessage = "Invalid URL"
            }
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = SignInRequest(email: email, password: password)
        do {
            let jsonData = try JSONEncoder().encode(body)
            request.httpBody = jsonData

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw URLError(.badServerResponse)
            }
            
            if !(200...299).contains(httpResponse.statusCode) {
                // Try to see if the server returned an error message in the body
                let errorString = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw NSError(domain: "AuthService", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "Server error (\(httpResponse.statusCode)): \(errorString)"])
            }

            // Attempt to decode the user object
            let user = try JSONDecoder().decode(User.self, from: data)
            
            await MainActor.run {
                self.signedInUser = user
                self.isLoading = false
            }
        } catch let decodingError as DecodingError {
            // Log the error for debugging (in a real app, you might use a logging framework)
            print("Decoding error: \(decodingError)")
            let errorDescription: String
            switch decodingError {
            case .typeMismatch(let type, let context):
                errorDescription = "Type mismatch for \(type): \(context.debugDescription)"
            case .valueNotFound(let type, let context):
                errorDescription = "Value not found for \(type): \(context.debugDescription)"
            case .keyNotFound(let key, let context):
                errorDescription = "Key '\(key.stringValue)' not found: \(context.debugDescription)"
            case .dataCorrupted(let context):
                errorDescription = "Data corrupted: \(context.debugDescription)"
            @unknown default:
                errorDescription = "Unknown decoding error"
            }
            
            await MainActor.run {
                self.errorMessage = "Data error: \(errorDescription)"
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }
}

// MARK: - Views

struct LoginView: View {
    @ObservedObject var authService: AuthService
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        VStack(spacing: 20) {
            Text("Sign In")
                .font(.largeTitle)
                .fontWeight(.bold)

            VStack(alignment: .leading) {
                Text("Email")
                    .font(.caption)
                TextField("Enter your email", text: $email)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)
            }

            VStack(alignment: .leading) {
                Text("Password")
                    .font(.caption)
                SecureField("Enter your password", text: $password)
                    .textFieldStyle(.roundedBorder)
            }

            if let error = authService.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }

            Button(action: {
                Task {
                    await authService.signIn(email: email, password: password)
                }
            }) {
                if authService.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Sign In")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(authService.isLoading || email.isEmpty || password.isEmpty)
        }
        .padding()
    }
}

struct HomeView: View {
    let user: User

    var body: some View {
        VStack(spacing: 20) {
            Text("Welcome Home!")
                .font(.largeTitle)

            VStack(alignment: .leading, spacing: 10) {
                Text("Name: \(user.user.firstName ?? "N/A")")
                Text("Email: \(user.user.email)")
            }
            .font(.headline)
            .padding()
            .background(Color.secondary.opacity(0.1))
            .cornerRadius(10)
        }
    }
}

struct ContentView: View {
    @StateObject private var authService = AuthService()

    var body: some View {
        Group {
            if let user = authService.signedInUser {
                HomeView(user: user)
            } else {
                LoginView(authService: authService)
            }
        }
    }
}

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
