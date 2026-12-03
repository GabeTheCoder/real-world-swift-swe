
import Foundation

nonisolated struct SignInRequest: Requestable {
    
    typealias R = SignInResponse
    var method: RequestMethod { .post }
    var route: String { "/sign-in" }
    var auth: Bool { false }
    let email: String
    let password: String

}
