import SwiftUI

struct BaseConfigColumn: View {
    @ObservedObject var vm: MainViewModel

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            ScrollView {
                VStack(spacing: 16) {
                    screenEditor
                    Divider()
                    hrbaseSection
                    Divider()
                    hrMobileAdsSection
                }
                .padding(14)
            }
            Divider()
            generateButton
        }
        .frame(minWidth: 280, maxWidth: 380)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Cấu hình")
                .font(.headline)
            Spacer()
            if let screen = vm.selectedScreen {
                Text(screen.name)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(12)
    }

    // MARK: - Screen Editor

    @ViewBuilder
    private var screenEditor: some View {
        if let screen = vm.selectedScreen {
            ScreenEditorView(screen: screen, onUpdate: vm.updateScreen)
        } else {
            Text("Chọn màn hình ở cột trái để chỉnh sửa")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - HRBaseApp

    private var hrbaseSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(
                title: "HRBaseApp",
                subtitle: "pod 'HRBaseApp'",
                iconName: "cube.box.fill",
                color: .blue,
                selectedCount: vm.selectedSubspecs.count,
                total: HRBaseSubspec.allCases.count,
                onSelectAll: {
                    vm.selectedSubspecs = Set(HRBaseSubspec.allCases)
                },
                onDeselectAll: {
                    vm.selectedSubspecs = []
                }
            )

            ForEach(HRBaseSubspec.allCases) { subspec in
                FeatureToggleRow(
                    label: subspec.rawValue,
                    summary: subspec.summary,
                    isOn: vm.selectedSubspecs.contains(subspec)
                ) { on in
                    if on { vm.selectedSubspecs.insert(subspec) }
                    else  { vm.selectedSubspecs.remove(subspec) }
                }
            }
        }
    }

    // MARK: - HRMobileAds

    private var hrMobileAdsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(
                title: "HRMobileAds",
                subtitle: "pod 'HRMobileAds'",
                iconName: "megaphone.fill",
                color: .orange,
                selectedCount: vm.selectedModules.count,
                total: HRMobileAdsModule.allCases.count,
                onSelectAll: {
                    vm.selectedModules = Set(HRMobileAdsModule.allCases)
                },
                onDeselectAll: {
                    vm.selectedModules = []
                }
            )

            ForEach(HRMobileAdsModule.allCases) { module in
                FeatureToggleRow(
                    label: module.rawValue,
                    summary: module.summary,
                    isOn: vm.selectedModules.contains(module)
                ) { on in
                    if on { vm.selectedModules.insert(module) }
                    else  { vm.selectedModules.remove(module) }
                }
            }
        }
    }

    // MARK: - Generate Button

    private var generateButton: some View {
        Button(action: vm.generatePrompt) {
            Label(
                vm.isGenerating ? "Đang tạo..." : "Tạo Prompt",
                systemImage: vm.isGenerating ? "arrow.2.circlepath" : "sparkles"
            )
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .disabled(vm.isGenerating || (vm.selectedSubspecs.isEmpty && vm.selectedModules.isEmpty))
        .padding(12)
    }
}

// MARK: - Screen Editor View

private struct ScreenEditorView: View {
    @State private var draft: ScreenItem
    let onUpdate: (ScreenItem) -> Void

    init(screen: ScreenItem, onUpdate: @escaping (ScreenItem) -> Void) {
        self._draft = State(initialValue: screen)
        self.onUpdate = onUpdate
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Thông tin màn hình")
                .font(.subheadline).bold()

            LabeledField(label: "Tên màn") {
                TextField("VD: HomeScreen", text: $draft.name)
            }
            LabeledField(label: "Mô tả") {
                TextField("Mô tả chức năng màn hình", text: $draft.description, axis: .vertical)
                    .lineLimit(2...4)
            }
            LabeledField(label: "Tính năng") {
                TextField("VD: fetch data, search, filter", text: $draft.features, axis: .vertical)
                    .lineLimit(2...3)
            }
            LabeledField(label: "Flow") {
                TextField("VD: SplashScreen → HomeScreen", text: $draft.flow)
            }
            LabeledField(label: "Ghi chú") {
                TextField("Ghi chú thêm", text: $draft.notes, axis: .vertical)
                    .lineLimit(1...2)
            }
        }
        .onChange(of: draft.name)        { _ in onUpdate(draft) }
        .onChange(of: draft.description) { _ in onUpdate(draft) }
        .onChange(of: draft.features)    { _ in onUpdate(draft) }
        .onChange(of: draft.flow)        { _ in onUpdate(draft) }
        .onChange(of: draft.notes)       { _ in onUpdate(draft) }
        .onChange(of: draft.id)          { _ in }
    }
}

// MARK: - Sub-views

private struct SectionHeader: View {
    let title: String
    let subtitle: String
    let iconName: String
    let color: Color
    let selectedCount: Int
    let total: Int
    let onSelectAll: () -> Void
    let onDeselectAll: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 6) {
            Image(systemName: iconName)
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.subheadline).bold()
                Text(subtitle).font(.caption2).foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(selectedCount)/\(total)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.secondary.opacity(0.15))
                .clipShape(Capsule())
            Menu {
                Button("Chọn tất cả", action: onSelectAll)
                Button("Bỏ chọn tất cả", action: onDeselectAll)
            } label: {
                Image(systemName: "ellipsis.circle")
                    .foregroundStyle(.secondary)
            }
            .menuStyle(.borderlessButton)
            .frame(width: 22)
        }
    }
}

private struct FeatureToggleRow: View {
    let label: String
    let summary: String
    let isOn: Bool
    let onChange: (Bool) -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Toggle("", isOn: Binding(get: { isOn }, set: { onChange($0) }))
                .labelsHidden()
                .toggleStyle(.checkbox)
                .padding(.top, 1)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(.body, weight: isOn ? .semibold : .regular))
                Text(summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
    }
}

private struct LabeledField<Content: View>: View {
    let label: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            content()
                .textFieldStyle(.roundedBorder)
                .font(.system(.body))
        }
    }
}
