import SwiftUI
import AppKit

struct ScreenListColumn: View {
    @ObservedObject var vm: MainViewModel

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            if vm.screens.isEmpty {
                emptyState
            } else {
                screenList
            }
            Divider()
            addButton
        }
        .frame(minWidth: 240, maxWidth: 320)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Danh sách màn hình")
                .font(.headline)
            Spacer()
            Text("\(vm.screens.count) màn")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    // MARK: - Screen List

    private var screenList: some View {
        List(selection: $vm.selectedScreenID) {
            ForEach(vm.screens) { screen in
                ScreenCardView(screen: screen)
                    .tag(screen.id)
                    .contextMenu {
                        Button("Xoá màn hình", role: .destructive) {
                            vm.deleteScreen(screen)
                        }
                        Button("Nhân đôi") {
                            vm.duplicateScreen(screen)
                        }
                    }
            }
            .onMove(perform: vm.moveScreens)
        }
        .listStyle(.sidebar)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "rectangle.stack.badge.plus")
                .font(.system(size: 44))
                .foregroundStyle(.secondary.opacity(0.5))
            Text("Chưa có màn hình nào")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("Nhấn + để thêm màn hình đầu tiên")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    // MARK: - Add Button

    private var addButton: some View {
        Button(action: vm.addScreen) {
            Label("Thêm màn hình", systemImage: "plus")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.regular)
        .padding(12)
    }
}

// MARK: - Screen Card

private struct ScreenCardView: View {
    let screen: ScreenItem

    var body: some View {
        HStack(spacing: 10) {
            thumbnail
            info
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let data = screen.imageData, let nsImage = NSImage(data: data) {
            Image(nsImage: nsImage)
                .resizable()
                .scaledToFill()
                .frame(width: 40, height: 40)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.2), lineWidth: 0.5))
        } else {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.secondary.opacity(0.08))
                .frame(width: 40, height: 40)
                .overlay(
                    Image(systemName: "rectangle.on.rectangle")
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary.opacity(0.5))
                )
        }
    }

    private var info: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 4) {
                Image(systemName: screen.navigationType.icon)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                Text(screen.name.isEmpty ? "Chưa đặt tên" : screen.name)
                    .font(.system(.body, weight: .semibold))
                    .lineLimit(1)
                    .foregroundStyle(screen.name.isEmpty ? .secondary : .primary)
            }
            if !screen.summary.isEmpty {
                Text(screen.summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            if !screen.navigationFrom.isEmpty {
                Text("\(screen.navigationType.rawValue) \(screen.navigationFrom)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }
        }
    }
}
