import Foundation

public protocol CompressionServing: Sendable {
    func compress(_ job: FileJob) async throws -> URL
}

public enum CompressionError: Error, LocalizedError {
    case missingCompressionLevel

    public var errorDescription: String? {
        switch self {
        case .missingCompressionLevel:
            return "No se definió nivel de compresión."
        }
    }
}

public struct CompressionService: CompressionServing {
    public init() {}

    public func compress(_ job: FileJob) async throws -> URL {
        guard let level = job.compressionLevel else {
            throw CompressionError.missingCompressionLevel
        }

        let source = job.sourceURL
        let destination = source
            .deletingPathExtension()
            .appendingPathExtension("compressed.\(source.pathExtension)")

        let data = try Data(contentsOf: source)

        let reduced: Data
        switch level {
        case .highQuality:
            reduced = data
        case .balanced:
            reduced = Data(data.prefix(Int(Double(data.count) * 0.85)))
        case .maxReduction:
            reduced = Data(data.prefix(Int(Double(data.count) * 0.65)))
        }

        try reduced.write(to: destination, options: .atomic)
        return destination
    }
}
