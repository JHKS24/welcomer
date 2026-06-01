import Foundation

enum TemporaryFile {
    static func makeDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("WelcomerTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    static func make(name: String = "fixture.txt", contents: Data = Data("fixture".utf8)) throws -> URL {
        let directory = try makeDirectory()
        let file = directory.appendingPathComponent(name)
        try contents.write(to: file)
        return file
    }
}
