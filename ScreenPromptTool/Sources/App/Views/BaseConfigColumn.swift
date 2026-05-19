import SwiftUI
import AppKit

struct BaseConfigColumn: View {
    @ObservedObject var vm: MainViewModel

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            ScrollView {
                VStack(spacing: 0) {
                    if vm.selectedScreen != nil {
                        screenEditorSection
                        Divider().padding(.vertical, 10)
                    } else {
                        noSelectionHint
                    }
                    hrbaseSection
                    Divider().padding(.vertical, 10)
                    hrMobileAdsSection
                }
                .padding(14)
            }
            Divider()
            generateButton
        }
        .frame(minWidth: 300, maxWidth: 420)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Cấu hình")
                .font(.headline)
            Spacer()
            TextField("Tên project", text: $vm.projectName)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: 160)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    // MARK: - No Selection Hint

    private var noSelectionHint: some View {
        HStack(spacing: 6) {
            Image(systemName: "hand.point.left")
                .foregroundStyle(.secondary)
            Text("Chọn màn hình ở cột trái để chỉnh sửa")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.bottom, 10)
    }

    // MARK: - Screen Editor Section

    @ViewBuilder
    private var screenEditorSection: some View {
        if let screen = vm.selectedScreen {
            ScreenEditorView(screen: screen, onUpdate: vm.updateScreen)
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
                onSelectAll:   { vm.selectedSubspecs = Set(HRBaseSubspec.allCases) },
                onDeselectAll: { vm.selectedSubspecs = [] }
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
                onSelectAll:   { vm.selectedModules = Set(HRMobileAdsModule.allCases) },
                onDeselectAll: { vm.selectedModules = [] }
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

struct ScreenEditorView: View {
    @State private var draft: ScreenItem
    let onUpdate: (ScreenItem) -> Void
    @State private var isDroppingImage = false

    init(screen: ScreenItem, onUpdate: @escaping (ScreenItem) -> Void) {
        self._draft = State(initialValue: screen)
        self.onUpdate = onUpdate
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Thông tin màn hình")

            // Tên màn
            field(label: "Tên màn hình *") {
                TextField("VD: HomeScreen", text: $draft.name)
            }

            // Chức năng tóm tắt
            field(label: "Chức năng tóm tắt") {
                TextField("VD: Màn chính hiển thị danh sách bài viết", text: $draft.summary)
            }

            // Mô tả chi tiết
            field(label: "Mô tả chi tiết") {
                ZStack(alignment: .topLeading) {
                    if draft.description.isEmpty {
                        Text("Mô tả đầy đủ tính năng, UI, business logic...")
                            .foregroundStyle(.tertiary)
                            .font(.body)
                            .padding(.top, 7)
                            .padding(.leading, 4)
                            .allowsHitTesting(false)
                    }
                    TextEditor(text: $draft.description)
                        .scrollContentBackground(.hidden)
                        .frame(minHeight: 80, maxHeight: 160)
                }
                .padding(6)
                .background(Color(nsColor: .textBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.25)))
            }

            // Navigation
            sectionTitle("Navigation")

            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Loại")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Picker("", selection: $draft.navigationType) {
                        ForEach(NavigationType.allCases) { type in
                            Label(type.rawValue, systemImage: type.icon).tag(type)
                        }
                    }
                    .labelsHidden()
                    .frame(maxWidth: .infinity)
                }

                if draft.navigationType != .root {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(draft.navigationType == .push ? "Push từ màn" :
                             draft.navigationType == .present ? "Present từ màn" : "Tab")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        TextField("VD: SplashScreen", text: $draft.navigationFrom)
                    }
                }
            }

            // Ghi chú
            field(label: "Ghi chú (tuỳ chọn)") {
                TextField("Ghi chú thêm cho dev...", text: $draft.notes)
            }

            // Ảnh demo
            sectionTitle("Ảnh demo")
            imagePicker
        }
        .onChange(of: draft.name)           { _ in onUpdate(draft) }
        .onChange(of: draft.summary)        { _ in onUpdate(draft) }
        .onChange(of: draft.description)    { _ in onUpdate(draft) }
        .onChange(of: draft.navigationType) { _ in onUpdate(draft) }
        .onChange(of: draft.navigationFrom) { _ in onUpdate(draft) }
        .onChange(of: draft.notes)          { _ in onUpdate(draft) }
        .onChange(of: draft.imageData)      { _ in onUpdate(draft) }
        .onChange(of: draft.id)             { _ in } // identity guard
    }

    // MARK: - Image Picker

    @ViewBuilder
    private var imagePicker: some View {
        if let data = draft.imageData, let nsImage = NSImage(data: data) {
            imagePreview(nsImage)
        } else {
            imageDropZone
        }
    }

    private func imagePreview(_ nsImage: NSImage) -> some View {
        ZStack(alignment: .topTrailing) {
            Image(nsImage: nsImage)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: 200)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.secondary.opacity(0.2)))

            Button {
                draft.imageData = nil
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(.white, .black.opacity(0.7))
            }
            .buttonStyle(.plain)
            .padding(6)
        }
    }

    private var imageDropZone: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(isDroppingImage ? Color.accentColor.opacity(0.1) : Color.secondary.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(
                            isDroppingImage ? Color.accentColor : Color.secondary.opacity(0.25),
                            style: StrokeStyle(lineWidth: 1.5, dash: [6])
                        )
                )
                .frame(height: 90)

            VStack(spacing: 6) {
                Image(systemName: "photo.badge.plus")
                    .font(.system(size: 24))
                    .foregroundStyle(isDroppingImage ? .accentColor : .secondary)
                Text("Kéo thả ảnh vào đây hoặc nhấn để chọn")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { pickImage() }
        .onDrop(of: [.fileURL, .image], isTargeted: $isDroppingImage) { providers in
            handleDrop(providers)
        }
    }

    // MARK: - Image Actions

    private func pickImage() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.png, .jpeg, .gif, .heic, .webP]
        panel.allowsMultipleSelection = false
        panel.message = "Chọn ảnh demo cho màn hình"
        if panel.runModal() == .OK, let url = panel.url,
           let data = try? Data(contentsOf: url) {
            draft.imageData = data
        }
    }

    private func handleDrop(_ providers: [NSItemProvider]) -> Bool {
        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier("public.file-url") {
                provider.loadItem(forTypeIdentifier: "public.file-url") { item, _ in
                    guard let data = item as? Data,
                          let url = URL(dataRepresentation: data, relativeTo: nil),
                          let imgData = try? Data(contentsOf: url) else { return }
                    DispatchQueue.main.async { draft.imageData = imgData }
                }
                return true
            } else if provider.canLoadObject(ofClass: NSImage.self) {
                provider.loadObject(ofClass: NSImage.self) { obj, _ in
                    guard let img = obj as? NSImage,
                          let tiff = img.tiffRepresentation,
                          let bmp = NSBitmapImageRep(data: tiff),
                          let png = bmp.representation(using: .png, properties: [:]) else { return }
                    DispatchQueue.main.async { draft.imageData = png }
                }
                return true
            }
        }
        return false
    }

    // MARK: - Helpers

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundStyle(.primary)
    }

    private func field<C: View>(label: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            content()
                .textFieldStyle(.roundedBorder)
        }
    }
}

// MARK: - Shared Sub-views

struct SectionHeader: View {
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
            Image(systemName: iconName).foregroundStyle(color)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.subheadline).bold()
                Text(subtitle).font(.caption2).foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(selectedCount)/\(total)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 6).padding(.vertical, 2)
                .background(Color.secondary.opacity(0.15))
                .clipShape(Capsule())
            Menu {
                Button("Chọn tất cả", action: onSelectAll)
                Button("Bỏ chọn tất cả", action: onDeselectAll)
            } label: {
                Image(systemName: "ellipsis.circle").foregroundStyle(.secondary)
            }
            .menuStyle(.borderlessButton)
            .frame(width: 22)
        }
    }
}

struct FeatureToggleRow: View {
    let label: String
    let summary: String
    let isOn: Bool
    let onChange: (Bool) -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Toggle("", isOn: Binding(get: { isOn }, set: { onChange($0) }))
                .labelsHidden().toggleStyle(.checkbox).padding(.top, 1)
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.system(.body, weight: isOn ? .semibold : .regular))
                Text(summary).font(.caption).foregroundStyle(.secondary).lineLimit(2)
            }
        }
    }
}
