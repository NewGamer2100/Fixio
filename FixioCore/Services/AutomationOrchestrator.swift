import Foundation

public protocol AutomationOrchestrating: Sendable {
    func buildPlan(from rawInput: String) async -> DiagnosticPlan
}

public struct AutomationOrchestrator: AutomationOrchestrating {
    public init() {}

    public func buildPlan(from rawInput: String) async -> DiagnosticPlan {
        let language = inferLanguage(from: rawInput)
        let summary = summarizeIssue(from: rawInput)

        let steps = [
            "Normalizar error y extraer stacktrace clave.",
            "Buscar coincidencias en documentación oficial y issues recientes.",
            "Comparar 3 soluciones y priorizar por seguridad + compatibilidad.",
            "Proponer patch mínimo con explicación y validaciones.",
            "Solicitar confirmación antes de aplicar cambios locales."
        ]

        return DiagnosticPlan(
            inferredLanguage: language,
            issueSummary: summary,
            suggestedSteps: steps
        )
    }

    private func inferLanguage(from input: String) -> String {
        let lowered = input.lowercased()
        if lowered.contains("swift") || lowered.contains("xcode") { return "Swift" }
        if lowered.contains("python") || lowered.contains("traceback") { return "Python" }
        if lowered.contains("typescript") || lowered.contains("tsc") { return "TypeScript" }
        if lowered.contains("java") || lowered.contains("jvm") { return "Java" }
        return "Unknown"
    }

    private func summarizeIssue(from input: String) -> String {
        let sanitized = input
            .replacingOccurrences(of: "\n", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if sanitized.isEmpty {
            return "No se recibió contexto."
        }

        return String(sanitized.prefix(180))
    }
}
