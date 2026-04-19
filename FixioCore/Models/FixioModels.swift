import Foundation

public enum ConversionFormat: String, Codable, CaseIterable, Sendable {
    case png
    case jpg
    case heic
    case webp
    case pdf
    case txt
    case markdown
    case json
    case csv
}

public enum CompressionLevel: String, Codable, CaseIterable, Sendable {
    case highQuality
    case balanced
    case maxReduction
}

public struct FileJob: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let sourceURL: URL
    public var targetFormat: ConversionFormat?
    public var compressionLevel: CompressionLevel?

    public init(
        id: UUID = UUID(),
        sourceURL: URL,
        targetFormat: ConversionFormat? = nil,
        compressionLevel: CompressionLevel? = nil
    ) {
        self.id = id
        self.sourceURL = sourceURL
        self.targetFormat = targetFormat
        self.compressionLevel = compressionLevel
    }
}

public struct CodeMatch: Identifiable, Hashable, Sendable {
    public let id: UUID
    public let filePath: String
    public let lineNumber: Int
    public let lineText: String

    public init(id: UUID = UUID(), filePath: String, lineNumber: Int, lineText: String) {
        self.id = id
        self.filePath = filePath
        self.lineNumber = lineNumber
        self.lineText = lineText
    }
}

public struct WebSolution: Identifiable, Hashable, Sendable {
    public let id: UUID
    public let title: String
    public let url: URL
    public let snippet: String

    public init(id: UUID = UUID(), title: String, url: URL, snippet: String) {
        self.id = id
        self.title = title
        self.url = url
        self.snippet = snippet
    }
}

public struct DiagnosticPlan: Sendable {
    public let inferredLanguage: String
    public let issueSummary: String
    public let suggestedSteps: [String]

    public init(inferredLanguage: String, issueSummary: String, suggestedSteps: [String]) {
        self.inferredLanguage = inferredLanguage
        self.issueSummary = issueSummary
        self.suggestedSteps = suggestedSteps
    }
}
