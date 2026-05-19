# ScreenPromptTool

Công cụ macOS SwiftUI giúp tạo **prompt chi tiết** cho từng màn hình iOS từ thông tin do dev/BA nhập vào, kết hợp tự động với base library **HRBaseApp** và **HRMobileAds**.

---

## Mục đích

Thay vì viết prompt thủ công mỗi lần gen code cho 1 màn hình mới, tool này giúp bạn:

1. Nhập thông tin từng màn hình (tên, mô tả, flow, ảnh demo)
2. Tích chọn những subspec / module từ 2 base đang dùng trong project
3. Nhấn **Tạo Prompt** → nhận ngay file markdown chi tiết với code snippet thực tế

---

## Giao diện 3 cột

```
┌──────────────────┬────────────────────────┬──────────────────────────┐
│  Danh sách màn   │     Cấu hình           │     Prompt Preview       │
│                  │                        │                          │
│  [+] Thêm        │  Tên project: MyApp    │  # Prompt: MyApp         │
│                  │                        │                          │
│  ┌────────────┐  │  ── Màn đang chọn ──   │  ## Base đang dùng       │
│  │ 🏠 Home   │  │  Tên màn: HomeScreen   │  HRBaseApp: Router, HUD  │
│  │ Màn chính  │  │  Chức năng: ...        │  HRMobileAds: Banner...  │
│  └────────────┘  │  Mô tả chi tiết: ...   │                          │
│  ┌────────────┐  │  Navigation: Push từ   │  ## Màn 1: HomeScreen    │
│  │ ⚙️ Setting│  │  Ảnh demo: [drop here] │  ...code snippet...      │
│  │ Cài đặt   │  │                        │                          │
│  └────────────┘  │  ── HRBaseApp ──       │  [Copy] [Lưu .md]        │
│                  │  ☑ HUD  ☑ Router      │                          │
│  [Kéo để sắp]   │  ☑ Network  ☐ Realm   │                          │
│                  │                        │                          │
│                  │  ── HRMobileAds ──     │                          │
│                  │  ☑ Banner ☑ Native    │                          │
│                  │  ☐ Interstitial...     │                          │
│                  │                        │                          │
│                  │  [✨ Tạo Prompt]       │                          │
└──────────────────┴────────────────────────┴──────────────────────────┘
```

---

## Cài đặt & Chạy

**Yêu cầu:** macOS 13+, Xcode 15+

```bash
git clone <repo>
cd ScreenPromptTool
open ScreenPromptTool.xcodeproj
```

Nhấn **Run** trong Xcode. Không cần CocoaPods, SPM, hay thư viện ngoài.

---

## Cách sử dụng

### 1. Thêm màn hình

Nhấn nút **`+`** ở cột trái để tạo màn mới. Mỗi màn hình gồm:

| Trường | Mô tả |
|--------|-------|
| **Tên màn hình** | Tên class SwiftUI, ví dụ `HomeScreen` |
| **Chức năng tóm tắt** | 1 dòng mô tả ngắn gọn mục đích màn |
| **Mô tả chi tiết** | UI layout, business logic, edge cases |
| **Navigation** | Loại chuyển màn: Push / Present / Tab / Root + tên màn nguồn |
| **Ảnh demo** | Kéo thả hoặc click chọn ảnh PNG/JPG/HEIC |
| **Ghi chú** | Lưu ý thêm cho dev |

Có thể thêm bao nhiêu màn tuỳ ý. Kéo thả để sắp xếp lại thứ tự. Chuột phải → **Nhân đôi** hoặc **Xoá**.

### 2. Chọn base cần dùng

Cột giữa hiển thị toàn bộ subspec và module của 2 base. Tích vào những cái cần dùng trong project hiện tại:

**HRBaseApp** (12 subspec):
`Font` · `IAP` · `HUD` · `Router` · `Tracking` · `TrackingDatabuckets` · `Permission` · `Language` · `File` · `Realm` · `Network` · `Helper`

**HRMobileAds** (18 module):
`Setup+Consent` · `Tracking SDK` · `Banner` · `Native` · `Native Collapse` · `Custom Native` · `Interstitial (Legacy)` · `Rewarded (Legacy)` · `App Open/Resume (Legacy)` · `Highfloor Banner/Native/Interstitial/Rewarded/Resume` · `InterstitialNew (GMA)` · `RewardedNew (GMA)` · `AppOpenNew (GMA)` · `RewardedInterstitialNew (GMA)`

### 3. Tạo Prompt

Nhấn **`✨ Tạo Prompt`**. Cột phải hiển thị ngay prompt markdown gồm:

- Danh sách base + subspec đang dùng (tổng quan toàn project)
- Từng màn hình với: tóm tắt, mô tả, navigation flow
- **Code snippet thực tế** từ README của HRBaseApp / HRMobileAds tương ứng với những gì màn đó dùng
- Hướng dẫn setup trong AppDelegate / `@main`

### 4. Export

| Nút | Hành động |
|-----|-----------|
| **Copy** | Copy toàn bộ prompt vào clipboard |
| **Lưu .md** | Lưu ra file `ProjectName_screens.md` |
| **Tạo lại** | Gen lại prompt (sau khi sửa thông tin) |

---

## Cấu trúc project

```
ScreenPromptTool/
├── ScreenPromptTool.xcodeproj
└── Sources/App/
    ├── ScreenPromptToolApp.swift    Entry point
    ├── ContentView.swift            Layout 3 cột
    ├── Models/
    │   ├── ScreenItem.swift         Model 1 màn hình
    │   ├── HRBaseFeature.swift      12 subspec + code snippet
    │   └── HRMobileAdsFeature.swift 18 module + code snippet
    ├── ViewModels/
    │   └── MainViewModel.swift      State + business logic
    ├── Views/
    │   ├── ScreenListColumn.swift   Cột 1: danh sách màn
    │   ├── BaseConfigColumn.swift   Cột 2: form nhập + checkboxes
    │   └── PromptPreviewColumn.swift Cột 3: preview + export
    └── Services/
        ├── XLSXParser.swift         Parser xlsx thuần Swift
        └── PromptGenerator.swift    Engine tạo prompt markdown
```

---

## Base libraries

Tool này được thiết kế cho dự án sử dụng 2 base của **THE A-TEAM**:

- **[HRBaseApp](https://github.com/theateam2023/HRBaseApp)** — Foundation layer: Font, IAP, HUD, Router, Tracking, Permission, Language, File, Realm, Network, Helper
- **[HRMobileAds](https://github.com/theateam2023/HRMobileAds)** — Ads layer: Banner, Native, Interstitial, Rewarded, App Open (Legacy + GMA Preloading API, Highfloor, Triple Floor)

---

## License

MIT
