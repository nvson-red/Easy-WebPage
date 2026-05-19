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
    @Published var isGenerating = false

    // MARK: - Computed

    var selectedScreen: ScreenItem? {
        screens.first { $0.id == selectedScreenID }
    }

    // MARK: - Screen CRUD

    func addScreen() {
        let screen = ScreenItem.makeNew(index: screens.count + 1)
        screens.append(screen)
        selectedScreenID = screen.id
    }

    func deleteScreen(_ screen: ScreenItem) {
        screens.removeAll { $0.id == screen.id }
        selectedScreenID = screens.last?.id
    }

    func duplicateScreen(_ screen: ScreenItem) {
        var copy = screen
        copy.id = UUID()
        copy.name = screen.name + " (copy)"
        if let index = screens.firstIndex(where: { $0.id == screen.id }) {
            screens.insert(copy, at: index + 1)
        } else {
            screens.append(copy)
        }
        selectedScreenID = copy.id
    }

    func updateScreen(_ screen: ScreenItem) {
        if let index = screens.firstIndex(where: { $0.id == screen.id }) {
            screens[index] = screen
        }
    }

    func moveScreens(from offsets: IndexSet, to destination: Int) {
        screens.move(fromOffsets: offsets, toOffset: destination)
    }

    // MARK: - Generate Prompt

    func generatePrompt() {
        isGenerating = true
        generatedPrompt = PromptGenerator().generate(
            projectName: projectName,
            screens: screens,
            selectedSubspecs: selectedSubspecs,
            selectedModules: selectedModules
        )
        isGenerating = false
    }

    // MARK: - Export

    func copyPrompt() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(generatedPrompt, forType: .string)
    }

    func savePrompt() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "\(projectName.isEmpty ? "prompt" : projectName)_screens.md"
        panel.message = "Lưu file prompt"
        if panel.runModal() == .OK, let url = panel.url {
            try? generatedPrompt.write(to: url, atomically: true, encoding: .utf8)
        }
    }
}
