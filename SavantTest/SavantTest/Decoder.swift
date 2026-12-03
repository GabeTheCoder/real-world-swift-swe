
import Foundation

nonisolated struct Decoder {
    
    init() {}
    
    func decode<T: Codable>(_ type: T.Type, _ data: Data) throws(DecodeError) -> T {
        do {
            let result = try JSONDecoder().decode(type.self, from: data)
            return result
        } catch let DecodingError.keyNotFound(key, context) {
            var path = context.codingPath.map { $0.stringValue }
            path.append(key.stringValue)
            throw .missingProperty(path: path)
        } catch let DecodingError.valueNotFound(key, context) {
            let path = context.codingPath.map { $0.stringValue }
            let expected = String(describing: key)
            throw .undefinedValue(path: path, expected: expected)
        } catch let DecodingError.typeMismatch(key, context) {
            let path = context.codingPath.map { $0.stringValue }
            let expected = String(describing: key)
            throw .invalidType(path: path, expected: expected)
        } catch let DecodingError.dataCorrupted(context) {
            let path = context.codingPath.map { $0.stringValue }
            throw .invalid(path: path)
        } catch {
            throw .invalid(path: [])
        }
    }
    
}

nonisolated enum DecodeError: Error, Sendable, Codable {
    case missingProperty(path: [String])
    case undefinedValue(path: [String], expected: String)
    case invalidType(path: [String], expected: String)
    case invalid(path: [String])
}
