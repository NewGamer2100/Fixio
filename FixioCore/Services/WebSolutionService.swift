import Foundation

public protocol WebSolutionServing: Sendable {
    func searchSolutions(for query: String) async throws -> [WebSolution]
}

public enum WebSolutionError: Error, LocalizedError {
    case invalidQuery

    public var errorDescription: String? {
        switch self {
        case .invalidQuery:
            return "La consulta para buscar soluciones es inválida."
        }
    }
}

public struct WebSolutionService: WebSolutionServing {
    public init() {}

    public func searchSolutions(for query: String) async throws -> [WebSolution] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw WebSolutionError.invalidQuery
        }

        // MVP: resultados semilla, listos para reemplazar por integración con API real.
        let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return [
            WebSolution(
                title: "Search in Stack Overflow",
                url: URL(string: "https://stackoverflow.com/search?q=\(encoded)")!,
                snippet: "Resultados comunitarios para errores y trazas similares."
            ),
            WebSolution(
                title: "Search in GitHub Issues",
                url: URL(string: "https://github.com/search?q=\(encoded)&type=issues")!,
                snippet: "Incidencias reales y fixes en proyectos abiertos."
            ),
            WebSolution(
                title: "Search in Apple Developer Docs",
                url: URL(string: "https://developer.apple.com/search/?q=\(encoded)")!,
                snippet: "Documentación oficial para APIs y patrones en iOS/macOS."
            )
        ]
    }
}
