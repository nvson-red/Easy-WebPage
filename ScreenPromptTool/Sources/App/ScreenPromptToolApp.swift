import SwiftUI

@main
struct ScreenPromptToolApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 1100, minHeight: 700)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified)
        .commands {
            CommandGroup(replacing: .newItem) { }
            CommandMenu("File") {
                Button("Import xlsx / csv...") {
                    NotificationCenter.default.post(name: .importFile, object: nil)
                }
                .keyboardShortcut("o")

                Button("Tải template CSV...") {
                    NotificationCenter.default.post(name: .exportTemplate, object: nil)
                }

                Divider()

                Button("Lưu Prompt...") {
                    NotificationCenter.default.post(name: .savePrompt, object: nil)
                }
                .keyboardShortcut("s")
            }
        }
    }
}

extension Notification.Name {
    static let importFile    = Notification.Name("com.screenprompttool.importFile")
    static let exportTemplate = Notification.Name("com.screenprompttool.exportTemplate")
    static let savePrompt    = Notification.Name("com.screenprompttool.savePrompt")
}
