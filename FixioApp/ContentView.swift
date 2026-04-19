import SwiftUI
#if os(macOS)
import AppKit
#endif

struct ContentView: View {
    @ObservedObject var viewModel: AppViewModel

    var body: some View {
        TabView {
            convertTab
                .tabItem { Label("Convertir", systemImage: "arrow.triangle.2.circlepath") }

            compressTab
                .tabItem { Label("Comprimir", systemImage: "rectangle.compress.vertical") }

            codeSearchTab
                .tabItem { Label("Código", systemImage: "magnifyingglass") }

            autoSolveTab
                .tabItem { Label("Web Solve", systemImage: "sparkles") }
        }
        .padding()
    }

    private var convertTab: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Conversión de formato").font(.title2).bold()
            FilePickerRow(selectedFileURL: $viewModel.selectedFileURL)
            Picker("Formato destino", selection: $viewModel.conversionFormat) {
                ForEach(ConversionFormat.allCases, id: \.self) { format in
                    Text(format.rawValue.uppercased()).tag(format)
                }
            }
            .pickerStyle(.segmented)

            Button("Convertir") {
                Task { await viewModel.runConversion() }
            }
            .buttonStyle(.borderedProminent)

            StatusBox(text: viewModel.outputMessage)
            Spacer()
        }
    }

    private var compressTab: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Compresión y reducción").font(.title2).bold()
            FilePickerRow(selectedFileURL: $viewModel.selectedFileURL)

            Picker("Nivel", selection: $viewModel.compressionLevel) {
                Text("Alta calidad").tag(CompressionLevel.highQuality)
                Text("Balanceado").tag(CompressionLevel.balanced)
                Text("Máxima reducción").tag(CompressionLevel.maxReduction)
            }
            .pickerStyle(.segmented)

            Button("Comprimir") {
                Task { await viewModel.runCompression() }
            }
            .buttonStyle(.borderedProminent)

            StatusBox(text: viewModel.outputMessage)
            Spacer()
        }
    }

    private var codeSearchTab: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Búsqueda de código en tiempo real").font(.title2).bold()

            TextField("Consulta (texto o regex)", text: $viewModel.codeQuery)
                .textFieldStyle(.roundedBorder)

            TextField("Ruta raíz del proyecto", text: $viewModel.codeRootPath)
                .textFieldStyle(.roundedBorder)

            Toggle("Usar regex", isOn: $viewModel.isRegexEnabled)

            Button("Buscar") {
                Task { await viewModel.runCodeSearch() }
            }
            .buttonStyle(.borderedProminent)

            List(viewModel.codeMatches) { match in
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(match.filePath):\(match.lineNumber)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(match.lineText)
                        .font(.system(.body, design: .monospaced))
                }
            }

            StatusBox(text: viewModel.outputMessage)
        }
    }

    private var autoSolveTab: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Modo Asistente (buscar soluciones web)").font(.title2).bold()

            TextEditor(text: $viewModel.diagnosticInput)
                .frame(minHeight: 140)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.secondary.opacity(0.3)))

            Button("Analizar y buscar") {
                Task { await viewModel.runAutoSolve() }
            }
            .buttonStyle(.borderedProminent)

            if let plan = viewModel.diagnosticPlan {
                GroupBox("Plan sugerido") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Lenguaje inferido: \(plan.inferredLanguage)")
                        Text("Resumen: \(plan.issueSummary)")
                        ForEach(plan.suggestedSteps, id: \.self) { step in
                            Text("• \(step)")
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            List(viewModel.webSolutions) { solution in
                Link(destination: solution.url) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(solution.title).bold()
                        Text(solution.snippet).font(.caption)
                    }
                }
            }

            StatusBox(text: viewModel.outputMessage)
        }
    }
}

private struct StatusBox: View {
    let text: String

    var body: some View {
        Text(text.isEmpty ? "Sin estado todavía." : text)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .background(Color.secondary.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

private struct FilePickerRow: View {
    @Binding var selectedFileURL: URL?

    var body: some View {
        HStack {
            Text(selectedFileURL?.lastPathComponent ?? "No file selected")
                .lineLimit(1)
            Spacer()
#if os(iOS)
            Button("Seleccionar") {
                // Hook para UIDocumentPicker en integración de app real.
            }
#else
            Button("Seleccionar") {
                let panel = NSOpenPanel()
                panel.canChooseFiles = true
                panel.canChooseDirectories = false
                panel.allowsMultipleSelection = false
                if panel.runModal() == .OK {
                    selectedFileURL = panel.url
                }
            }
#endif
        }
        .padding(10)
        .background(Color.secondary.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
