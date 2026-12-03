
import Foundation

actor API {
    
    static let shared = API()
    var base: String { "https://savanthq.ai/api" }
    var token: String? { nil }

}
