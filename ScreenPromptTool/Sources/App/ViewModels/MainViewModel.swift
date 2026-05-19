import SwiftUI
import AppKit

@MainActor
final class MainViewModel: ObservableObject {

    // MARK: - Published

    @Published var screens: [ScreenItem] = []
    @Published var selectedScreenID: UUID? = nil
    @Published var projectName: String = "MyApp"
    @Published var selectedSubspecs: Set<HRBaseSubspec> = []
    @Published var selectedModules: Set<HRMobileAdsModule> = []
    @Published var generatedPrompt: String = ""
    @Published var importError: String? = nil
    @Published var isGenerating = false

    // MARK: - Computed

    var selectedScreen: ScreenItem? {
        screens.first { $0.id == selectedScreenID }
    }

    // MARK: - Import

    func importFile() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = []
        panel.allowsMultipleSelection = false
        panel.message = "Chọn file xlsx hoặc csv"
        panel.allowedContentTypes = []
        panel.canChooseFiles = true
        panel.canChooseDirectories = false

        if panel.runModal() == .OK, let url = panel.url {
            let ext = url.pathExtension.lowercased()
            switch ext {
            case "xlsx":
                importXLSX(url: url)
            case "csv":
                importCSV(url: url)
            default:
                importError = "Chỉ hỗ trợ file .xlsx và .csv"
            }
        }
    }

    private func importXLSX(url: URL) {
        do {
            let rows = try XLSXParser().parse(url: url)
            applyRows(rows)
            importError = nil
        } catch {
            importError = "Lỗi đọc xlsx: \(error.localizedDescription)"
        }
    }

    private func importCSV(url: URL) {
        do {
            let rows = try CSVParser().parse(url: url)
            applyRows(rows)
            importError = nil
        } catch {
            importError = "Lỗi đọc csv: \(error.localizedDescription)"
        }
    }

    private func applyRows(_ rows: [[String]]) {
        // Skip header row (first row)
        let dataRows = rows.dropFirst()
        screens = dataRows.compactMap { row in
            let cols = row + Array(repeating: "", count: max(0, 5 - row.count))
            let name = cols[0].trimmingCharacters(in: .whitespaces)
            guard !name.isEmpty else { return nil }
            return ScreenItem(
                name: name,
                description: cols[safe: 1] ?? "",
                features: cols[safe: 2] ?? "",
                flow: cols[safe: 3] ?? "",
                notes: cols[safe: 4] ?? ""
            )
        }
        if !screens.isEmpty {
            selectedScreenID = screens[0].id
        }
    }

    // MARK: - Export Template

    func exportTemplate() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "template_screens.csv"
        panel.allowedContentTypes = []
        panel.message = "Lưu file template CSV"
        if panel.runModal() == .OK, let url = panel.url {
            let content = CSVParser().generateTemplate()
            try? content.write(to: url, atomically: true, encoding: .utf8)
        }
    }

    // MARK: - Generate Prompt

    func generatePrompt() {
        isGenerating = true
        let generator = PromptGenerator()
        generatedPrompt = generator.generate(
            projectName: projectName,
            screens: screens,
            selectedSubspecs: selectedSubspecs,
            selectedModules: selectedModules
        )
        isGenerating = false
    }

    // MARK: - Copy & Save

    func copyPrompt() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(generatedPrompt, forType: .string)
    }

    func savePrompt() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "\(projectName.isEmpty ? "prompt" : projectName)_screens.md"
        panel.allowedContentTypes = []
        panel.message = "Lưu file prompt"
        if panel.runModal() == .OK, let url = panel.url {
            try? generatedPrompt.write(to: url, atomically: true, encoding: .utf8)
        }
    }

    // MARK: - Screen Editing

    func addScreen() {
        let screen = ScreenItem(name: "NewScreen", description: "", features: "", flow: "", notes: "")
        screens.append(screen)
        selectedScreenID = screen.id
    }

    func deleteScreen(_ screen: ScreenItem) {
        screens.removeAll { $0.id == screen.id }
        if selectedScreenID == screen.id {
            selectedScreenID = screens.first?.id
        }
    }

    func updateScreen(_ screen: ScreenItem) {
        if let index = screens.firstIndex(where: { $0.id == screen.id }) {
            screens[index] = screen
        }
    }

    func moveScreens(from offsets: IndexSet, to destination: Int) {
        screens.move(fromOffsets: offsets, toOffset: destination)
    }
}

// MARK: - Collection Helper

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
