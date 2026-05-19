import SwiftUI

struct PromptPreviewColumn: View {
    @ObservedObject var vm: MainViewModel
    @State private var showCopied = false

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            promptContent
            Divider()
            toolbar
        }
        .frame(minWidth: 400)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Prompt Preview")
                .font(.headline)
            Spacer()
            if !vm.generatedPrompt.isEmpty {
                Text("\(vm.generatedPrompt.count) ký tự")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.secondary.opacity(0.12))
                    .clipShape(Capsule())
            }
        }
        .padding(12)
    }

    // MARK: - Prompt Content

    private var promptContent: some View {
        Group {
            if vm.generatedPrompt.isEmpty {
                emptyState
            } else {
                ScrollView {
                    TextEditor(text: .constant(vm.generatedPrompt))
                        .font(.system(.body, design: .monospaced))
                        .scrollContentBackground(.hidden)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .textBackgroundColor))
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkles")
                .font(.system(size: 48))
                .foregroundStyle(.secondary.opacity(0.6))

            VStack(spacing: 6) {
                Text("Prompt chưa được tạo")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Text("Chọn màn hình, tích các base/module cần dùng\nrồi nhấn \"Tạo Prompt\"")
                    .font(.subheadline)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 4) {
                Image(systemName: "1.circle.fill")
                Text("Import xlsx")
                Image(systemName: "arrow.right")
                Image(systemName: "2.circle.fill")
                Text("Chọn base")
                Image(systemName: "arrow.right")
                Image(systemName: "3.circle.fill")
                Text("Tạo Prompt")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Toolbar

    private var toolbar: some View {
        HStack(spacing: 10) {
            Button(action: copyPrompt) {
                Label(
                    showCopied ? "Đã copy!" : "Copy",
                    systemImage: showCopied ? "checkmark.circle.fill" : "doc.on.doc"
                )
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(vm.generatedPrompt.isEmpty)
            .foregroundStyle(showCopied ? .green : .primary)

            Button(action: vm.savePrompt) {
                Label("Lưu .md", systemImage: "square.and.arrow.down")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(vm.generatedPrompt.isEmpty)

            Button(action: vm.generatePrompt) {
                Label("Tạo lại", systemImage: "arrow.counterclockwise")
            }
            .buttonStyle(.borderedProminent)
            .disabled(vm.selectedSubspecs.isEmpty && vm.selectedModules.isEmpty)
        }
        .controlSize(.regular)
        .padding(12)
    }

    // MARK: - Actions

    private func copyPrompt() {
        vm.copyPrompt()
        showCopied = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            showCopied = false
        }
    }
}
