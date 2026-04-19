import Foundation

public protocol CodeSearchServing: Sendable {
    func search(
        query: String,
        in rootURL: URL,
        fileExtensions: Set<String>,
        isRegex: Bool
    ) async throws -> [CodeMatch]
}

public struct CodeSearchService: CodeSearchServing {
    public init() {}

    public func search(
        query: String,
        in rootURL: URL,
        fileExtensions: Set<String>,
        isRegex: Bool
    ) async throws -> [CodeMatch] {
        let files = try collectFiles(in: rootURL, fileExtensions: fileExtensions)
        let expression = isRegex ? try NSRegularExpression(pattern: query) : nil

        return try await withThrowingTaskGroup(of: [CodeMatch].self) { group in
            for file in files {
                group.addTask {
                    try self.scan(file: file, query: query, regex: expression)
                }
            }

            var all: [CodeMatch] = []
            for try await matches in group {
                all.append(contentsOf: matches)
            }
            return all.sorted {
                if $0.filePath == $1.filePath { return $0.lineNumber < $1.lineNumber }
                return $0.filePath < $1.filePath
            }
        }
    }

    private func collectFiles(in rootURL: URL, fileExtensions: Set<String>) throws -> [URL] {
        let keys: [URLResourceKey] = [.isRegularFileKey, .nameKey]
        let enumerator = FileManager.default.enumerator(
            at: rootURL,
            includingPropertiesForKeys: keys,
            options: [.skipsHiddenFiles]
        )

        var output: [URL] = []
        while let fileURL = enumerator?.nextObject() as? URL {
            let ext = fileURL.pathExtension.lowercased()
            if fileExtensions.isEmpty || fileExtensions.contains(ext) {
                output.append(fileURL)
            }
        }

        return output
    }

    private func scan(file: URL, query: String, regex: NSRegularExpression?) throws -> [CodeMatch] {
        let text = (try? String(contentsOf: file, encoding: .utf8)) ?? ""
        let lines = text.components(separatedBy: .newlines)

        var found: [CodeMatch] = []
        for (index, line) in lines.enumerated() {
            if let regex {
                let range = NSRange(location: 0, length: (line as NSString).length)
                if regex.firstMatch(in: line, options: [], range: range) != nil {
                    found.append(CodeMatch(filePath: file.path, lineNumber: index + 1, lineText: line))
                }
            } else if line.localizedCaseInsensitiveContains(query) {
                found.append(CodeMatch(filePath: file.path, lineNumber: index + 1, lineText: line))
            }
        }

        return found
    }
}
