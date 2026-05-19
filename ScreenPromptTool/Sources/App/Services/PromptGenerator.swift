import Foundation

final class PromptGenerator {

    func generate(
        projectName: String,
        screens: [ScreenItem],
        selectedSubspecs: Set<HRBaseSubspec>,
        selectedModules: Set<HRMobileAdsModule>
    ) -> String {
        var lines: [String] = []

        lines.append("# Prompt: \(projectName.isEmpty ? "iOS App" : projectName)")
        lines.append("")
        lines.append("---")
        lines.append("")

        // Global base context
        lines.append("## Base đang sử dụng trong toàn project")
        lines.append("")
        lines.append(globalBaseSection(subspecs: selectedSubspecs, modules: selectedModules))

        if !screens.isEmpty {
            lines.append("---")
            lines.append("")
            lines.append("## Danh sách màn hình cần tạo")
            lines.append("")
            for (index, screen) in screens.enumerated() {
                lines.append(screenSection(index: index + 1, screen: screen,
                                           subspecs: selectedSubspecs, modules: selectedModules))
            }
        }

        lines.append("---")
        lines.append("")
        lines.append(setupInstructions(subspecs: selectedSubspecs, modules: selectedModules))

        return lines.joined(separator: "\n")
    }

    // MARK: - Global Base Section

    private func globalBaseSection(subspecs: Set<HRBaseSubspec>, modules: Set<HRMobileAdsModule>) -> String {
        var lines: [String] = []

        if !subspecs.isEmpty {
            lines.append("### HRBaseApp (pod 'HRBaseApp')")
            lines.append("Subspecs đang dùng: **\(subspecs.map(\.rawValue).sorted().joined(separator: ", "))**")
            lines.append("")
            for sub in HRBaseSubspec.allCases where subspecs.contains(sub) {
                lines.append("- **\(sub.rawValue)**: \(sub.summary)")
            }
        }

        lines.append("")

        if !modules.isEmpty {
            lines.append("### HRMobileAds (pod 'HRMobileAds')")
            lines.append("Modules đang dùng: **\(modules.map(\.rawValue).sorted().joined(separator: ", "))**")
            lines.append("")
            for mod in HRMobileAdsModule.allCases where modules.contains(mod) {
                lines.append("- **\(mod.rawValue)**: \(mod.summary)")
            }
        }

        return lines.joined(separator: "\n")
    }

    // MARK: - Screen Section

    private func screenSection(index: Int, screen: ScreenItem,
                                subspecs: Set<HRBaseSubspec>,
                                modules: Set<HRMobileAdsModule>) -> String {
        var lines: [String] = []

        lines.append("### Màn \(index): \(screen.name)")
        lines.append("")

        if !screen.summary.isEmpty {
            lines.append("**Chức năng tóm tắt:** \(screen.summary)")
            lines.append("")
        }

        if !screen.description.isEmpty {
            lines.append("**Mô tả chi tiết:**")
            lines.append(screen.description)
            lines.append("")
        }

        // Navigation
        let navLine: String
        switch screen.navigationType {
        case .root:
            navLine = "Màn gốc (Root) — không có màn nguồn"
        case .push:
            navLine = screen.navigationFrom.isEmpty
                ? "Push từ màn khác"
                : "Push từ `\(screen.navigationFrom)`"
        case .present:
            navLine = screen.navigationFrom.isEmpty
                ? "Present (modal) từ màn khác"
                : "Present (modal) từ `\(screen.navigationFrom)`"
        case .tab:
            navLine = screen.navigationFrom.isEmpty
                ? "Thuộc TabBar"
                : "Tab trong `\(screen.navigationFrom)`"
        }
        lines.append("**Navigation:** \(navLine)")
        lines.append("")

        if screen.imageData != nil {
            lines.append("**Ảnh demo:** *(đính kèm trong file gốc)*")
            lines.append("")
        }

        if !screen.notes.isEmpty {
            lines.append("**Ghi chú:** \(screen.notes)")
            lines.append("")
        }

        // HRBaseApp usage for this screen
        let relevantSubspecs = relevantSubspecsForScreen(screen, from: subspecs)
        if !relevantSubspecs.isEmpty {
            lines.append("**HRBaseApp — áp dụng cho màn này:**")
            lines.append("")
            for sub in relevantSubspecs {
                lines.append("#### \(sub.rawValue)")
                lines.append("```swift")
                lines.append(sub.promptSnippet)
                lines.append("```")
                lines.append("")
            }
        }

        // HRMobileAds usage for this screen
        let relevantModules = relevantModulesForScreen(screen, from: modules)
        if !relevantModules.isEmpty {
            lines.append("**HRMobileAds — áp dụng cho màn này:**")
            lines.append("")
            for mod in relevantModules {
                lines.append("#### \(mod.rawValue)")
                lines.append("```swift")
                lines.append(mod.promptSnippet)
                lines.append("```")
                lines.append("")
            }
        }

        // Always include base subspecs as context
        let baseSubspecs = alwaysApplicableSubspecs(from: subspecs)
        if !baseSubspecs.isEmpty {
            lines.append("**HRBaseApp — luôn dùng trên mọi màn:**")
            lines.append("")
            for sub in baseSubspecs {
                lines.append("#### \(sub.rawValue)")
                lines.append("```swift")
                lines.append(sub.promptSnippet)
                lines.append("```")
                lines.append("")
            }
        }

        lines.append("")
        return lines.joined(separator: "\n")
    }

    // MARK: - Helpers

    private func relevantSubspecsForScreen(_ screen: ScreenItem, from subspecs: Set<HRBaseSubspec>) -> [HRBaseSubspec] {
        let combined = "\(screen.name) \(screen.summary) \(screen.description) \(screen.notes)".lowercased()
        return HRBaseSubspec.allCases.filter { sub in
            guard subspecs.contains(sub) && !alwaysApplicableSubspecs(from: subspecs).contains(sub) else { return false }
            return screenMentions(combined, sub)
        }
    }

    private func relevantModulesForScreen(_ screen: ScreenItem, from modules: Set<HRMobileAdsModule>) -> [HRMobileAdsModule] {
        let combined = "\(screen.name) \(screen.summary) \(screen.description) \(screen.notes)".lowercased()
        return HRMobileAdsModule.allCases.filter { mod in
            guard modules.contains(mod) else { return false }
            return screenMentions(combined, mod)
        }
    }

    private func alwaysApplicableSubspecs(from subspecs: Set<HRBaseSubspec>) -> [HRBaseSubspec] {
        [.hud, .router, .tracking].filter { subspecs.contains($0) }
    }

    private func screenMentions(_ text: String, _ subspec: HRBaseSubspec) -> Bool {
        switch subspec {
        case .font:               return text.contains("font") || text.contains("text") || text.contains("chữ")
        case .iap:                return text.contains("mua") || text.contains("premium") || text.contains("vip")
                                         || text.contains("iap") || text.contains("purchase") || text.contains("subscription")
        case .hud:                return false // covered by always applicable
        case .router:             return false // covered by always applicable
        case .tracking:           return false // covered by always applicable
        case .trackingDatabuckets:return text.contains("track") || text.contains("analytic") || text.contains("theo dõi")
        case .permission:         return text.contains("camera") || text.contains("location") || text.contains("notification")
                                         || text.contains("photo") || text.contains("micr") || text.contains("quyền")
        case .language:           return text.contains("language") || text.contains("ngôn ngữ") || text.contains("locale")
        case .file:               return text.contains("file") || text.contains("lưu") || text.contains("ảnh") || text.contains("image")
        case .realm:              return text.contains("local") || text.contains("database") || text.contains("lưu trữ") || text.contains("realm")
        case .network:            return text.contains("api") || text.contains("network") || text.contains("server") || text.contains("fetch")
        case .helper:             return text.contains("web") || text.contains("video") || text.contains("mail") || text.contains("safari")
        }
    }

    private func screenMentions(_ text: String, _ module: HRMobileAdsModule) -> Bool {
        switch module {
        case .setupConsent, .trackingSDK:
            return false // handled globally
        case .banner:
            return text.contains("banner") || text.contains("quảng cáo")
        case .native, .nativeCollapse, .customNative:
            return text.contains("native") || text.contains("quảng cáo")
        case .interstitialLegacy, .highfloorInterstitial, .interstitialNew:
            return text.contains("interstitial") || text.contains("toàn màn") || text.contains("quảng cáo")
        case .rewardedLegacy, .highfloorRewarded, .rewardedNew, .rewardedInterstitialNew:
            return text.contains("reward") || text.contains("thưởng")
        case .appOpenLegacy, .highfloorResume, .appOpenNew:
            return text.contains("app open") || text.contains("resume") || text.contains("foreground") || text.contains("splash")
        case .highfloorBanner:
            return text.contains("banner") || text.contains("quảng cáo")
        case .highfloorNative:
            return text.contains("native") || text.contains("quảng cáo")
        }
    }

    // MARK: - Setup Instructions

    private func setupInstructions(subspecs: Set<HRBaseSubspec>, modules: Set<HRMobileAdsModule>) -> String {
        var lines: [String] = []
        lines.append("## Setup trong App Entry (AppDelegate / @main App)")
        lines.append("")
        lines.append("```swift")
        lines.append("// Podfile")
        if !subspecs.isEmpty {
            let specs = subspecs.map(\.rawValue).sorted()
            lines.append("pod 'HRBaseApp', :subspecs => \(specs.map { "'\($0)'" }.joined(separator: ", "))")
        }
        if !modules.isEmpty {
            lines.append("pod 'HRMobileAds'")
        }
        lines.append("```")
        lines.append("")

        if subspecs.contains(.iap) {
            lines.append("```swift")
            lines.append("// IAP Setup")
            lines.append("HBIAPSetup.config = .init(productIds: [MyStoreID.premium])")
            lines.append("HBIAPManager.shared.sync()")
            lines.append("```")
            lines.append("")
        }

        if modules.contains(.setupConsent) {
            lines.append("```swift")
            lines.append("// Ads Setup")
            lines.append("Task { await HAAdSetup.shared.setupRemoteConfigAndConsent(isDev: false) }")
            lines.append("```")
            lines.append("")
        }

        if modules.contains(.appOpenNew) || modules.contains(.appOpenLegacy) {
            lines.append("```swift")
            lines.append("// App Open — gọi 1 lần trong App init")
            if modules.contains(.appOpenNew) {
                lines.append("HAAppOpenNewAdManager.shared.startListening(id: .init(id: \"YOUR_APP_OPEN_ID\", adFormat: \"app_open\"), screenName: \"app_open\")")
            } else {
                lines.append("HAResumeAdManager.shared.startListening(id: .init(id: \"YOUR_APP_OPEN_ID\"))")
            }
            lines.append("```")
            lines.append("")
        }

        return lines.joined(separator: "\n")
    }
}
