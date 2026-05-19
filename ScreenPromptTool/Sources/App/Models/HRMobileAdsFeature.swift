import Foundation

enum HRMobileAdsModule: String, CaseIterable, Identifiable, Codable {
    case setupConsent          = "Setup + Consent"
    case trackingSDK           = "Tracking SDK"
    case banner                = "Banner"
    case native                = "Native"
    case nativeCollapse        = "Native Collapse"
    case customNative          = "Custom Native"
    case interstitialLegacy    = "Interstitial (Legacy)"
    case rewardedLegacy        = "Rewarded (Legacy)"
    case appOpenLegacy         = "App Open/Resume (Legacy)"
    case highfloorBanner       = "Highfloor Banner"
    case highfloorNative       = "Highfloor Native"
    case highfloorInterstitial = "Highfloor Interstitial"
    case highfloorRewarded     = "Highfloor Rewarded"
    case highfloorResume       = "Highfloor Resume"
    case interstitialNew       = "InterstitialNew (GMA)"
    case rewardedNew           = "RewardedNew (GMA)"
    case appOpenNew            = "AppOpenNew (GMA)"
    case rewardedInterstitialNew = "RewardedInterstitialNew (GMA)"

    var id: String { rawValue }

    var summary: String {
        switch self {
        case .setupConsent:            return "HAAdSetup, remote config, isShowAds"
        case .trackingSDK:             return "Adjust / AppMetrica / AppsFlyer / Meta / Tiktok"
        case .banner:                  return "HABannerAdUIView, adaptive/collapsible"
        case .native:                  return "HANativeAdUIView, preload, unified layout"
        case .nativeCollapse:          return "HANativeCollapsibleAdUIView, collapse/expand"
        case .customNative:            return "HABaseNativeAdView, custom XIB"
        case .interstitialLegacy:      return "HAInterAdLoader, preload + show"
        case .rewardedLegacy:          return "HARewardAdLoader, reward callback"
        case .appOpenLegacy:           return "HAResumeAdManager, auto foreground"
        case .highfloorBanner:         return "HABannerAdLoaderHF, high+normal tier"
        case .highfloorNative:         return "HANativeAdLoaderHF, high+normal tier"
        case .highfloorInterstitial:   return "HAInterAdLoaderHF, high+normal tier"
        case .highfloorRewarded:       return "HARewardAdLoaderHF"
        case .highfloorResume:         return "HAResumeAdManagerHF"
        case .interstitialNew:         return "Auto buffer, HF + Triple Floor"
        case .rewardedNew:             return "Auto buffer, HF + Triple Floor"
        case .appOpenNew:              return "Auto foreground, HF + Triple Floor"
        case .rewardedInterstitialNew: return "Rewarded + Interstitial combo, buffer"
        }
    }

    var promptSnippet: String {
        switch self {
        case .setupConsent:
            return """
            // Setup Ads toàn cục (trong @main App init hoặc AppDelegate)
            Task {
                await HAAdSetup.shared.setupRemoteConfigAndConsent(isDev: false)
            }
            // Kiểm tra trước khi show bất kỳ ad nào:
            guard HAAdSetup.shared.isShowAds else { return }
            """
        case .trackingSDK:
            return """
            // Tracking SDK (chọn 1 loại tuỳ project):
            HAAdSetup.shared.setupAdjust(token: "ADJUST_TOKEN", isDev: false)
            // hoặc AppMetrica:
            HAAdSetup.shared.setupAppMetrica(key: "APPMETRICA_KEY")
            // hoặc AppsFlyer:
            HAAdSetup.shared.setupAppsFlyer(devKey: "DEV_KEY", appId: "APP_ID")
            """
        case .banner:
            return """
            // Banner Ad trong SwiftUI (cuối màn hình)
            @State private var isBannerHidden = false

            HABannerAdUIView(
                unitId: .init(id: "ca-app-pub-xxx/banner_id"),
                type: .adaptive,          // hoặc .collapsible
                isHidden: $isBannerHidden
            )
            .frame(height: 50)
            // Banner tự ẩn khi user là VIP
            """
        case .native:
            return """
            // Native Ad trong SwiftUI
            @State private var isAdHidden = false

            if let loader = HANativeAdManager.shared.getLoader(adName: .nativeHome) {
                HANativeAdUIView(
                    type: .unified(.option_1),
                    loader: loader,
                    isHidden: $isAdHidden
                )
                .frame(height: 300)
            }
            // Setup trong AppDelegate:
            // HANativeAdManager.shared.setupLoader(adName: .nativeHome, type: .unified(.option_1), id: .init(id: "..."))
            // Preload: HANativeAdManager.shared.getLoader(adName: .nativeHome)?.preLoad()
            """
        case .nativeCollapse:
            return """
            // Native Collapse Ad (có animation thu/mở)
            @State private var isHidden = false
            @State private var adHeight: CGFloat = 260

            if let loader = HANativeAdManager.shared.getLoader(adName: .nativeCollapse), !isHidden {
                HANativeCollapsibleAdUIView(
                    loader: loader,
                    collapseType: .small,
                    isNeedReload: $isNeedReload,
                    isHidden: $isHidden
                ) {
                    withAnimation(.easeInOut(duration: 0.3)) { adHeight = 60 }
                }
                .frame(height: adHeight)
            }
            """
        case .customNative:
            return """
            // Custom Native Ad View (tự thiết kế layout XIB)
            // 1. Tạo file MyCustomNativeAdView.swift + .xib kế thừa HABaseNativeAdView
            // 2. Register loader với type .custom:
            HANativeAdManager.shared.setupLoader(
                adName: .nativeCustom,
                type: .custom(nibName: "MyCustomNativeAdView", bundle: .main),
                id: .init(id: "ca-app-pub-xxx/native_id")
            )
            // 3. Dùng như Native thông thường
            """
        case .interstitialLegacy:
            return """
            // Interstitial Ad (Legacy) — setup trong AppDelegate
            HAInterAdManager.shared.setupLoader(adName: .home, id: .init(id: "ca-app-pub-xxx/inter_id"))
            HAInterAdManager.shared.getLoader(adName: .home)?.preLoad()

            // Hiển thị khi cần (ví dụ sau khi hoàn thành action):
            Task {
                try await HAInterAdManager.shared.getLoader(adName: .home)?.showAd()
            }
            """
        case .rewardedLegacy:
            return """
            // Rewarded Ad (Legacy)
            let rewardedLoader = HARewardAdLoader(id: .init(id: "ca-app-pub-xxx/reward_id"))
            rewardedLoader.preLoad()

            // Hiển thị và xử lý reward:
            Task {
                do {
                    let didReward = try await rewardedLoader.showAd()
                    if didReward { /* Thưởng cho user */ }
                } catch { print(error) }
            }
            """
        case .appOpenLegacy:
            return """
            // App Open Ad (Legacy) — tự động show khi app vào foreground
            // Setup trong AppDelegate/SceneDelegate:
            HAResumeAdManager.shared.startListening(id: .init(id: "ca-app-pub-xxx/appopen_id"))

            // Ngăn show ad trên màn hình cụ thể (ví dụ paywall):
            YourView()
                .haBlockResumeAd()
            """
        case .highfloorBanner:
            return """
            // Highfloor Banner (ưu tiên high tier)
            @State private var isBannerHidden = false

            HABannerAdUIView(
                highId: .init(id: "ca-app-pub-xxx/banner_high"),
                normalId: .init(id: "ca-app-pub-xxx/banner_normal"),
                remoteKey: .banner_mode_hf,
                type: .adaptive,
                isHidden: $isBannerHidden
            )
            .frame(height: 50)
            """
        case .highfloorNative:
            return """
            // Highfloor Native (ưu tiên high tier)
            @State private var isNativeHidden = false

            HANativeAdUIView(
                highId: .init(id: "ca-app-pub-xxx/native_high"),
                normalId: .init(id: "ca-app-pub-xxx/native_normal"),
                remoteKey: .native_mode_hf,
                type: .unified(.option_1),
                isHidden: $isNativeHidden
            )
            .frame(height: 300)
            """
        case .highfloorInterstitial:
            return """
            // Highfloor Interstitial (ưu tiên high tier)
            let interHF = HAInterAdLoaderHF(
                highId: .init(id: "ca-app-pub-xxx/inter_high"),
                normalId: .init(id: "ca-app-pub-xxx/inter_normal"),
                remoteKey: .inter_mode_hf
            )
            Task { try? await interHF.preLoad() }

            // Hiển thị (tự ưu tiên high nếu có):
            Task { try await interHF.showAd() }
            """
        case .highfloorRewarded:
            return """
            // Highfloor Rewarded (ưu tiên high tier)
            let rewardHF = HARewardAdLoaderHF(
                highId: .init(id: "ca-app-pub-xxx/reward_high"),
                normalId: .init(id: "ca-app-pub-xxx/reward_normal"),
                remoteKey: .reward_mode_hf
            )
            Task { try? await rewardHF.preLoad() }
            Task {
                let didReward = try await rewardHF.showAd()
                if didReward { /* Thưởng user */ }
            }
            """
        case .highfloorResume:
            return """
            // Highfloor App Open Resume
            HAResumeAdManagerHF.shared.startListeningHF(
                highId: .init(id: "ca-app-pub-xxx/appopen_high"),
                normalId: .init(id: "ca-app-pub-xxx/appopen_normal"),
                remoteKey: .resume_mode_hf
            )
            """
        case .interstitialNew:
            return """
            // InterstitialNew (GMA Preloading — tự động buffer)
            // Config (1 lần trong App init):
            HAAdSetup.shared.interstitialNewConfig = HAInterstitialNewAdConfig(gapTime: 30, bufferSize: 2)
            HAInterstitialNewAdManager.shared.setupLoader(
                adName: .home,
                id: .init(id: "ca-app-pub-xxx/inter_id", adFormat: "interstitial")
            )
            HAInterstitialNewAdManager.shared.getLoader(adName: .home)?.startPreload(screenName: "home")

            // Hiển thị (SDK tự refill buffer):
            Task {
                try await HAInterstitialNewAdManager.shared.getLoader(adName: .home)?.showAd(screenName: "home")
            }
            """
        case .rewardedNew:
            return """
            // RewardedNew (GMA Preloading)
            HAAdSetup.shared.rewardedNewConfig = HARewardedNewAdConfig(gapTime: 0, bufferSize: 2)
            HARewardedNewAdManager.shared.setupLoader(
                adName: .reward,
                id: .init(id: "ca-app-pub-xxx/reward_id", adFormat: "rewarded")
            )
            HARewardedNewAdManager.shared.getLoader(adName: .reward)?.startPreload(screenName: "reward")

            Task {
                let didReward = try await HARewardedNewAdManager.shared.getLoader(adName: .reward)?.showAd() ?? false
                if didReward { /* Thưởng user */ }
            }
            """
        case .appOpenNew:
            return """
            // AppOpenNew (GMA Preloading — tự lắng nghe foreground)
            HAAdSetup.shared.appOpenNewConfig = HAAppOpenNewAdConfig(
                gapTime: 60,
                bufferSize: 1,
                notShowVCs: [PaywallViewController.self]
            )
            // Gọi 1 lần trong App init:
            HAAppOpenNewAdManager.shared.startListening(
                id: .init(id: "ca-app-pub-xxx/appopen_id", adFormat: "app_open"),
                screenName: "app_open"
            )
            // Block màn hình cụ thể:
            HAAppOpenNewAdManager.shared.blockShowAd = true  // khi vào paywall
            HAAppOpenNewAdManager.shared.blockShowAd = false // khi thoát
            """
        case .rewardedInterstitialNew:
            return """
            // RewardedInterstitialNew (GMA Preloading)
            HAAdSetup.shared.rewardedInterstitialNewConfig = HARewardedInterstitialNewAdConfig(gapTime: 30, bufferSize: 2)
            HARewardedInterstitialNewAdManager.shared.setupLoader(
                adName: .rewardedInter,
                id: .init(id: "ca-app-pub-xxx/ri_id", adFormat: "rewarded_interstitial")
            )
            HARewardedInterstitialNewAdManager.shared.getLoader(adName: .rewardedInter)?.startPreload(screenName: "home")

            Task {
                let didReward = try await HARewardedInterstitialNewAdManager.shared.getLoader(adName: .rewardedInter)?.showAd() ?? false
            }
            """
        }
    }
}
