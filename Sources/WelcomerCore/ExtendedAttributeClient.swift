import Darwin
import Foundation

public enum WelcomerAttribute {
    public static let quarantine = "com.apple.quarantine"
    public static let whereFroms = "com.apple.metadata:kMDItemWhereFroms"
}

public struct ExtendedAttributeError: Error, CustomStringConvertible, Sendable {
    public var operation: String
    public var path: String
    public var attributeName: String?
    public var errnoCode: Int32

    public var description: String {
        let attribute = attributeName.map { " \($0)" } ?? ""
        return "\(operation)\(attribute) failed for \(path): \(String(cString: strerror(errnoCode)))"
    }
}

public protocol ExtendedAttributeClient: Sendable {
    func listAttributeNames(at url: URL, options: Int32) throws -> [String]
    func readAttribute(name: String, at url: URL, options: Int32) throws -> Data
    func removeAttribute(name: String, at url: URL, options: Int32) throws
}

public extension ExtendedAttributeClient {
    func listAttributeNames(at url: URL) throws -> [String] {
        try listAttributeNames(at: url, options: 0)
    }

    func readAttribute(name: String, at url: URL) throws -> Data {
        try readAttribute(name: name, at: url, options: 0)
    }

    func removeAttribute(name: String, at url: URL) throws {
        try removeAttribute(name: name, at: url, options: 0)
    }
}

public struct SystemExtendedAttributeClient: ExtendedAttributeClient {
    public init() {}

    public func listAttributeNames(at url: URL, options: Int32 = 0) throws -> [String] {
        try url.withUnsafeFileSystemRepresentation { pathPointer in
            guard let pathPointer else {
                throw makeError(operation: "listxattr", path: url.path, attributeName: nil, errnoCode: EINVAL)
            }

            let size = listxattr(pathPointer, nil, 0, options)
            guard size >= 0 else {
                throw currentError(operation: "listxattr", path: url.path, attributeName: nil)
            }
            guard size > 0 else {
                return []
            }

            var buffer = [CChar](repeating: 0, count: size)
            let readSize = listxattr(pathPointer, &buffer, buffer.count, options)
            guard readSize >= 0 else {
                throw currentError(operation: "listxattr", path: url.path, attributeName: nil)
            }

            return parseNullSeparatedNames(buffer: buffer, count: readSize)
        }
    }

    public func readAttribute(name: String, at url: URL, options: Int32 = 0) throws -> Data {
        try url.withUnsafeFileSystemRepresentation { pathPointer in
            guard let pathPointer else {
                throw makeError(operation: "getxattr", path: url.path, attributeName: name, errnoCode: EINVAL)
            }

            let size = getxattr(pathPointer, name, nil, 0, 0, options)
            guard size >= 0 else {
                throw currentError(operation: "getxattr", path: url.path, attributeName: name)
            }
            guard size > 0 else {
                return Data()
            }

            var data = Data(count: size)
            let readSize = data.withUnsafeMutableBytes { rawBuffer in
                getxattr(pathPointer, name, rawBuffer.baseAddress, rawBuffer.count, 0, options)
            }
            guard readSize >= 0 else {
                throw currentError(operation: "getxattr", path: url.path, attributeName: name)
            }
            if readSize != data.count {
                data.removeSubrange(readSize..<data.count)
            }
            return data
        }
    }

    public func removeAttribute(name: String, at url: URL, options: Int32 = 0) throws {
        try url.withUnsafeFileSystemRepresentation { pathPointer in
            guard let pathPointer else {
                throw makeError(operation: "removexattr", path: url.path, attributeName: name, errnoCode: EINVAL)
            }

            let result = removexattr(pathPointer, name, options)
            guard result == 0 else {
                if errno == ENOATTR && name == WelcomerAttribute.quarantine {
                    return
                }
                throw currentError(operation: "removexattr", path: url.path, attributeName: name)
            }
        }
    }

    public func setAttribute(name: String, value: Data, at url: URL, options: Int32 = 0) throws {
        try url.withUnsafeFileSystemRepresentation { pathPointer in
            guard let pathPointer else {
                throw makeError(operation: "setxattr", path: url.path, attributeName: name, errnoCode: EINVAL)
            }

            let result = value.withUnsafeBytes { rawBuffer in
                setxattr(pathPointer, name, rawBuffer.baseAddress, rawBuffer.count, 0, options)
            }
            guard result == 0 else {
                throw currentError(operation: "setxattr", path: url.path, attributeName: name)
            }
        }
    }

    private func parseNullSeparatedNames(buffer: [CChar], count: Int) -> [String] {
        var names: [String] = []
        var start = 0
        for index in 0..<count where buffer[index] == 0 {
            if index > start {
                let bytes = buffer[start..<index].map { UInt8(bitPattern: $0) }
                names.append(String(decoding: bytes, as: UTF8.self))
            }
            start = index + 1
        }
        return names
    }

    private func currentError(operation: String, path: String, attributeName: String?) -> ExtendedAttributeError {
        makeError(operation: operation, path: path, attributeName: attributeName, errnoCode: errno)
    }

    private func makeError(operation: String, path: String, attributeName: String?, errnoCode: Int32) -> ExtendedAttributeError {
        ExtendedAttributeError(operation: operation, path: path, attributeName: attributeName, errnoCode: errnoCode)
    }
}
