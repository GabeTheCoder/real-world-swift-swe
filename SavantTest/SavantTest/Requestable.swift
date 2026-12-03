
import Foundation

protocol Requestable: Sendable, Codable {
    
    associatedtype R: Sendable & Codable
    var method: RequestMethod { get }
    var route: String { get }
    var auth: Bool { get }
    
    func result() async throws -> R

}

extension Requestable {
    
    func result() async throws(RequestError) -> R {
        let base = await API.shared.base
        let token = await API.shared.token
        let request = Request(method, "\(base)\(route)", auth ? .token(data: token) : .none, self)
        return try await request.result(R.self)
    }

}
