import SwiftUI

struct ScreenListColumn: View {
    @ObservedObject var vm: MainViewModel

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            screenList
            Divider()
            footer
        }
        .frame(minWidth: 240, maxWidth: 320)
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Màn hình")
                    .font(.headline)
                Spacer()
                Button(action: vm.addScreen) {
                    Image(systemName: "plus")
                }
                .buttonStyle(.plain)
                .help("Thêm màn hình")
            }

            TextField("Tên project", text: $vm.projectName)
                .textFieldStyle(.roundedBorder)
        }
        .padding(12)
    }

    // MARK: - Screen List

    private var screenList: some View {
        Group {
            if vm.screens.isEmpty {
                emptyState
            } else {
                List(selection: $vm.selectedScreenID) {
                    ForEach(vm.screens) { screen in
                        ScreenRowView(screen: screen, isSelected: screen.id == vm.selectedScreenID)
                            .tag(screen.id)
                            .contextMenu {
                                Button("Xoá màn hình", role: .destructive) {
                                    vm.deleteScreen(screen)
                                }
                            }
                    }
                    .onMove(perform: vm.moveScreens)
                }
                .listStyle(.sidebar)
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            Text("Chưa có màn hình nào")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("Import file xlsx/csv hoặc thêm thủ công")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    // MARK: - Footer

    private var footer: some View {
        VStack(spacing: 6) {
            if let error = vm.importError {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.horizontal, 12)
            }

            HStack(spacing: 8) {
                Button(action: vm.importFile) {
                    Label("Import", systemImage: "square.and.arrow.down")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)

                Button(action: vm.exportTemplate) {
                    Label("Template", systemImage: "doc.badge.plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .help("Tải về file CSV mẫu để điền")
            }
        }
        .padding(10)
    }
}

// MARK: - Screen Row

private struct ScreenRowView: View {
    let screen: ScreenItem
    let isSelected: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(screen.name)
                .font(.system(.body, weight: .medium))
                .lineLimit(1)
            if !screen.flow.isEmpty {
                Text(screen.flow)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 2)
    }
}
