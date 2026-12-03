
import Foundation

nonisolated struct Request<T: Sendable & Codable>: Sendable, Codable {
    
    private var method: RequestMethod
    private var url: String
    private var auth: RequestAuth
    private var data: T?
    
    init(_ method: RequestMethod, _ url: String, _ auth: RequestAuth, _ data: T? = Data?.none) {
        self.method = method
        self.url = url
        self.auth = auth
        self.data = data
    }
    
    func result<R: Sendable & Codable>(_ type: R.Type) async throws(RequestError) -> R {
        try await perform(type)
    }
    
    @concurrent private func perform<R: Codable>(_ type: R.Type) async throws(RequestError) -> R {
        guard let url = URL(string: url) else { throw .url }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if case .token(let auth) = auth {
            guard let auth else { throw .auth }
            request.addValue(auth, forHTTPHeaderField: "Authorization")
        }
        
        if let data {
            guard let data = try? JSONEncoder().encode(data) else { throw .request }
            request.httpBody = data
        }
        
        guard let (data, response) = try? await URLSession.shared.data(for: request) else { throw .network }
        
        guard let response = response as? HTTPURLResponse else {
            let data = String(data: data, encoding: .utf8)
            throw .server(data: data, code: nil)
        }
        
        guard 200...299 ~= response.statusCode else {
            let data = String(data: data, encoding: .utf8)
            throw .server(data: data, code: response.statusCode)
        }
        
        do {
            let result = try Decoder().decode(type.self, data)
            return result
        } catch {
            let data = String(data: data, encoding: .utf8)
            throw .response(data: data, error: error)
        }
    }
    
}

nonisolated enum RequestMethod: String, Sendable, Codable {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

nonisolated enum RequestAuth: Sendable, Codable {
    case none
    case token(data: String?)
}

nonisolated enum RequestError: Error, Sendable, Codable {
    case url
    case auth
    case request
    case network
    case server(data: String?, code: Int?)
    case response(data: String?, error: DecodeError)
}
