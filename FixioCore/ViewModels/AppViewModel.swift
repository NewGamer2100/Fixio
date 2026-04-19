import Foundation

@MainActor
public final class AppViewModel: ObservableObject {
    @Published public var selectedFileURL: URL?
    @Published public var outputMessage: String = ""

    @Published public var conversionFormat: ConversionFormat = .pdf
    @Published public var compressionLevel: CompressionLevel = .balanced

    @Published public var codeQuery: String = ""
    @Published public var codeRootPath: String = ""
    @Published public var isRegexEnabled: Bool = false
    @Published public var codeMatches: [CodeMatch] = []

    @Published public var diagnosticInput: String = ""
    @Published public var diagnosticPlan: DiagnosticPlan?
    @Published public var webSolutions: [WebSolution] = []

    private let fileConversionService: FileConversionServing
    private let compressionService: CompressionServing
    private let codeSearchService: CodeSearchServing
    private let webSolutionService: WebSolutionServing
    private let automationOrchestrator: AutomationOrchestrating

    public init(
        fileConversionService: FileConversionServing = FileConversionService(),
        compressionService: CompressionServing = CompressionService(),
        codeSearchService: CodeSearchServing = CodeSearchService(),
        webSolutionService: WebSolutionServing = WebSolutionService(),
        automationOrchestrator: AutomationOrchestrating = AutomationOrchestrator()
    ) {
        self.fileConversionService = fileConversionService
        self.compressionService = compressionService
        self.codeSearchService = codeSearchService
        self.webSolutionService = webSolutionService
        self.automationOrchestrator = automationOrchestrator
    }

    public func runConversion() async {
        guard let selectedFileURL else {
            outputMessage = "Selecciona un archivo primero."
            return
        }

        do {
            let job = FileJob(sourceURL: selectedFileURL, targetFormat: conversionFormat)
            let outputURL = try await fileConversionService.convert(job)
            outputMessage = "Archivo convertido: \(outputURL.path)"
        } catch {
            outputMessage = "Error al convertir: \(error.localizedDescription)"
        }
    }

    public func runCompression() async {
        guard let selectedFileURL else {
            outputMessage = "Selecciona un archivo primero."
            return
        }

        do {
            let job = FileJob(sourceURL: selectedFileURL, compressionLevel: compressionLevel)
            let outputURL = try await compressionService.compress(job)
            outputMessage = "Archivo comprimido: \(outputURL.path)"
        } catch {
            outputMessage = "Error al comprimir: \(error.localizedDescription)"
        }
    }

    public func runCodeSearch() async {
        guard !codeQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            outputMessage = "Ingresa un texto o regex a buscar."
            return
        }

        let path = codeRootPath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !path.isEmpty else {
            outputMessage = "Ingresa la ruta del proyecto a indexar."
            return
        }

        do {
            let rootURL = URL(fileURLWithPath: path)
            let extensions: Set<String> = ["swift", "m", "mm", "h", "py", "js", "ts", "tsx", "json", "yml", "yaml"]
            codeMatches = try await codeSearchService.search(
                query: codeQuery,
                in: rootURL,
                fileExtensions: extensions,
                isRegex: isRegexEnabled
            )
            outputMessage = "Coincidencias encontradas: \(codeMatches.count)"
        } catch {
            outputMessage = "Error en búsqueda: \(error.localizedDescription)"
        }
    }

    public func runAutoSolve() async {
        let plan = await automationOrchestrator.buildPlan(from: diagnosticInput)
        diagnosticPlan = plan

        do {
            webSolutions = try await webSolutionService.searchSolutions(for: diagnosticInput)
            outputMessage = "Plan generado + \(webSolutions.count) fuentes web sugeridas."
        } catch {
            webSolutions = []
            outputMessage = "Plan generado, pero falló la búsqueda web: \(error.localizedDescription)"
        }
    }
}
