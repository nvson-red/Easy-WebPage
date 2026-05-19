import SwiftUI

struct ContentView: View {
    @StateObject private var vm = MainViewModel()

    var body: some View {
        HSplitView {
            ScreenListColumn(vm: vm)
            BaseConfigColumn(vm: vm)
            PromptPreviewColumn(vm: vm)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
