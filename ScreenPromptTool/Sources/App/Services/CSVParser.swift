import Foundation

final class CSVParser {

    func parse(url: URL) throws -> [[String]] {
        let content = try String(contentsOf: url, encoding: .utf8)
        return parseCSVString(content)
    }

    func parseCSVString(_ content: String) -> [[String]] {
        var rows: [[String]] = []
        var currentRow: [String] = []
        var currentField = ""
        var inQuotes = false
        var i = content.startIndex

        while i < content.endIndex {
            let char = content[i]
            let next = content.index(after: i)

            if inQuotes {
                if char == "\"" {
                    if next < content.endIndex && content[next] == "\"" {
                        currentField.append("\"")
                        i = content.index(after: next)
                        continue
                    } else {
                        inQuotes = false
                    }
                } else {
                    currentField.append(char)
                }
            } else {
                switch char {
                case "\"":
                    inQuotes = true
                case ",":
                    currentRow.append(currentField)
                    currentField = ""
                case "\r":
                    if next < content.endIndex && content[next] == "\n" {
                        i = content.index(after: i)
                    }
                    fallthrough
                case "\n":
                    currentRow.append(currentField)
                    currentField = ""
                    rows.append(currentRow)
                    currentRow = []
                default:
                    currentField.append(char)
                }
            }
            i = content.index(after: i)
        }

        currentRow.append(currentField)
        if currentRow.contains(where: { !$0.isEmpty }) {
            rows.append(currentRow)
        }

        return rows
    }

    // MARK: - Template Generator

    func generateTemplate() -> String {
        let header = ScreenItem.csvHeaders.joined(separator: ",")
        let example1 = [
            "SplashScreen",
            "Màn hình khởi động. Hiển thị logo app và load config ban đầu",
            "Show app open ad, khởi tạo IAP và network config",
            "→ HomeScreen",
            "Thời gian hiển thị tối thiểu 2s"
        ].map { "\"\($0)\"" }.joined(separator: ",")

        let example2 = [
            "HomeScreen",
            "Màn hình chính. Hiển thị danh sách nội dung với banner và native ad",
            "Fetch data từ API, hiển thị banner ở cuối màn, native ad ở item thứ 3",
            "SplashScreen → HomeScreen → DetailScreen",
            "Pull to refresh, infinite scroll"
        ].map { "\"\($0)\"" }.joined(separator: ",")

        let example3 = [
            "PremiumScreen",
            "Màn hình mua Premium / VIP. Hiển thị các gói và nút mua",
            "Fetch IAP products, mua gói, restore, check VIP status",
            "HomeScreen → PremiumScreen",
            "Block app open ad khi đang ở màn này"
        ].map { "\"\($0)\"" }.joined(separator: ",")

        return [header, example1, example2, example3].joined(separator: "\n")
    }
}
