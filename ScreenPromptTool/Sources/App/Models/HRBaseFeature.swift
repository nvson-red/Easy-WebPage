import Foundation

enum HRBaseSubspec: String, CaseIterable, Identifiable, Codable {
    case font = "Font"
    case iap = "IAP"
    case hud = "HUD"
    case router = "Router"
    case tracking = "Tracking"
    case trackingDatabuckets = "TrackingDatabuckets"
    case permission = "Permission"
    case language = "Language"
    case file = "File"
    case realm = "Realm"
    case network = "Network"
    case helper = "Helper"

    var id: String { rawValue }

    var summary: String {
        switch self {
        case .font:               return "Custom font, .hbFont(), .hbMFont()"
        case .iap:                return "In-App Purchase, VIP check, @HBFetchProducts"
        case .hud:                return "Loading HUD + Toast"
        case .router:             return "Type-safe navigation, HBRouter push/pop"
        case .tracking:           return "Log event, screen active, user properties"
        case .trackingDatabuckets:return "HBNavigationTracker, HBFeatureTracker, duration/retry"
        case .permission:         return "Camera, Location, Notification, Photo..."
        case .language:           return "Multi-language, runtime switch, .hbLocalized()"
        case .file:               return "HBFileManager async CRUD"
        case .realm:              return "Local DB, HBRealmManager CRUD + observe"
        case .network:            return "HBNetworkService, HBNetworkListener"
        case .helper:             return "WebView, VideoPlayer, BlurView, extensions"
        }
    }

    var promptSnippet: String {
        switch self {
        case .font:
            return """
            // Font: Áp dụng custom font cho Text
            Text("Tiêu đề")
                .hbFont(.xl, weight: .semibold)
            Text("Nội dung")
                .hbFont(.m, weight: .regular)
            """
        case .iap:
            return """
            // IAP: Kiểm tra VIP và mua sản phẩm
            @HBFetchProducts([MyStoreID.premium]) var products

            // Mua
            Task { await HBIAPManager.shared.purchase(product: product) }
            // Restore
            Task { await HBIAPManager.shared.restorePurchases() }
            // Check VIP
            if HBUserVip.shared.isUserVip { /* ẩn ads, mở premium */ }
            // Test VIP trong DEBUG: dùng HBVipTestView()
            """
        case .hud:
            return """
            // HUD: Hiển thị loading và toast
            HBHud.show()           // Loading mặc định
            HBHud.hide()           // Ẩn loading
            HBHud.showToast("Đã lưu thành công!")
            HBHud.showToast("Lỗi kết nối", position: .bottom)
            """
        case .router:
            return """
            // Router: Navigate type-safe
            // Định nghĩa routes trong enum Route: HBRoutable
            router.push(to: .detail(item))   // Push màn
            router.pop()                      // Quay lại
            router.popToRoot()                // Về root
            // Inject router qua @EnvironmentObject
            """
        case .tracking:
            return """
            // Tracking: Log màn hình và sự kiện
            .hbLogScreenActive("ten_man_hinh")   // Log mỗi lần appear
            .hbLogOneScreenActive("ten_man")      // Log 1 lần duy nhất

            Tracking.log(.action_name)
            Tracking.log(.purchase, params: [.action_type: "iap"])
            Tracking.logUserProperties(name: "user_type", value: "vip")
            """
        case .trackingDatabuckets:
            return """
            // TrackingDatabuckets: Theo dõi hành vi chi tiết
            // Khi user nhấn nút chuyển màn:
            HBNavigationTracker.shared.recordButtonTap("btn_ten_nut")
            // Khi vào màn mới (hbOnLoad):
            HBNavigationTracker.shared.trackEnterScreen("ten_man")

            // Theo dõi tính năng:
            HBFeatureTracker.shared.trackFeatureStart(featureName: "ten_tinh_nang")
            HBFeatureTracker.shared.trackFeatureEnd(featureName: "ten_tinh_nang", result: "success")
            """
        case .permission:
            return """
            // Permission: Xin quyền trước khi dùng tính năng
            Task {
                let status = await HBPermission.camera.request()
                if status == .authorized { /* mở camera */ }
            }
            // Các loại: .camera, .location, .notification, .photoLibrary,
            //           .microphone, .contacts, .bluetooth, .faceID, ...
            """
        case .language:
            return """
            // Language: Đa ngôn ngữ và đổi ngôn ngữ runtime
            Text("hello_key".hbLocalized())      // Lấy chuỗi đã localize
            AppLanguage.set(.vi)                  // Đổi sang tiếng Việt
            let code = AppLanguage.code           // "vi"
            // Root view cần attach: .hbApplyAppLocale(AppLanguage.self)
            """
        case .file:
            return """
            // File: Lưu và đọc file async
            Task {
                let url = try await HBFileManager.shared.saveImage(image, named: "photo.jpg", in: .documents)
                let loaded = await HBFileManager.shared.image(named: "photo.jpg", in: .documents)
                try await HBFileManager.shared.deleteItem(at: url)
            }
            """
        case .realm:
            return """
            // Realm: Local database
            // Lưu object
            try? HBRealmManager.shared.add(myObject)
            // Fetch với filter
            let items: [MyModel] = try HBRealmManager.shared.fetch(
                MyModel.self,
                predicate: { $0.isActive == true },
                sort: [SortDescriptor(keyPath: "createdAt", ascending: false)]
            )
            // Observe live updates
            token = try? HBRealmManager.shared.observe(MyModel.self, queue: .main) { change in }
            // Xoá
            try? HBRealmManager.shared.delete(MyModel.self, predicate: ...)
            """
        case .network:
            return """
            // Network: Gọi API với HBNetworkService
            // Định nghĩa request (struct conform HBAPIRequest)
            // Gọi API:
            let loading = HBLoadingHandler(show: { HBHud.show() }, hide: { HBHud.hide() })
            let response = try await HBNetworkService.shared.requestAsync(myRequest, loading: loading)

            // Theo dõi trạng thái mạng:
            .onReceive(HBNetworkListener.shared.statusPublisher) { status in
                // status: .available / .unavailable / .unknown
            }
            """
        case .helper:
            return """
            // Helper: Các tiện ích hay dùng
            HBSafariWebView(url: url)        // Mở web trong app
            HBWebView(url: url)              // WebView tuỳ chỉnh
            HBMailView(recipient: "...")     // Gửi mail
            // HBConstants, HBNumberScale, extensions trên String/Color/View...
            """
        }
    }
}
