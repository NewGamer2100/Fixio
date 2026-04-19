import Foundation

public protocol FileConversionServing: Sendable {
    func convert(_ job: FileJob) async throws -> URL
}

public enum FileConversionError: Error, LocalizedError {
    case missingTargetFormat
    case unsupportedSource

    public var errorDescription: String? {
        switch self {
        case .missingTargetFormat:
            return "No se especificó el formato de destino."
        case .unsupportedSource:
            return "El archivo de origen no es compatible para este convertidor base."
        }
    }
}

public struct FileConversionService: FileConversionServing {
    public init() {}

    public func convert(_ job: FileJob) async throws -> URL {
        guard let targetFormat = job.targetFormat else {
            throw FileConversionError.missingTargetFormat
        }

        let source = job.sourceURL
        let destination = source
            .deletingPathExtension()
            .appendingPathExtension(targetFormat.rawValue)

        // MVP: copia como placeholder para probar flujo completo.
        // En siguientes iteraciones reemplazar por engines por tipo.
        let data = try Data(contentsOf: source)
        try data.write(to: destination, options: .atomic)
        return destination
    }
}
