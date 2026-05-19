import Foundation

struct ScreenItem: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var description: String
    var features: String
    var flow: String
    var notes: String

    static let csvHeaders = ["Screen Name", "Mô tả", "Tính năng chính", "Flow (màn trước → sau)", "Ghi chú"]

    static let empty = ScreenItem(name: "", description: "", features: "", flow: "", notes: "")
}
