import Foundation

enum NavigationType: String, Codable, CaseIterable, Identifiable {
    case root      = "Màn gốc (Root)"
    case push      = "Push từ"
    case present   = "Present từ"
    case tab       = "Tab trong"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .root:    return "house.fill"
        case .push:    return "arrow.right.square"
        case .present: return "square.stack"
        case .tab:     return "rectangle.split.3x1"
        }
    }
}

struct ScreenItem: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String = ""
    var summary: String = ""         // Chức năng tóm tắt
    var description: String = ""     // Mô tả chi tiết
    var navigationType: NavigationType = .push
    var navigationFrom: String = ""  // Tên màn nguồn
    var notes: String = ""
    var imageData: Data? = nil       // Ảnh demo

    static func makeNew(index: Int) -> ScreenItem {
        ScreenItem(name: "Screen\(index)", summary: "", description: "",
                   navigationType: .push, navigationFrom: "", notes: "", imageData: nil)
    }
}
