import Foundation

final class XLSXParser: NSObject {

    // MARK: - Public

    func parse(url: URL) throws -> [[String]] {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let zipURL = tempDir.appendingPathComponent("workbook.zip")
        try FileManager.default.copyItem(at: url, to: zipURL)

        let unzipDir = tempDir.appendingPathComponent("unzipped")
        try unzip(source: zipURL, destination: unzipDir)

        let sharedStringsURL = unzipDir.appendingPathComponent("xl/sharedStrings.xml")
        let sharedStrings = (try? parseSharedStrings(at: sharedStringsURL)) ?? []

        let sheetURL = unzipDir.appendingPathComponent("xl/worksheets/sheet1.xml")
        guard FileManager.default.fileExists(atPath: sheetURL.path) else {
            throw XLSXError.sheetNotFound
        }
        return parseSheet(at: sheetURL, sharedStrings: sharedStrings)
    }

    // MARK: - Private

    private func unzip(source: URL, destination: URL) throws {
        try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true)
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
        process.arguments = ["-o", source.path, "-d", destination.path]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else {
            throw XLSXError.unzipFailed
        }
    }

    // MARK: - Sheet Parser

    private func parseSheet(at url: URL, sharedStrings: [String]) -> [[String]] {
        let parser = CellXMLParser(sharedStrings: sharedStrings)
        let xmlParser = XMLParser(contentsOf: url)!
        xmlParser.delegate = parser
        xmlParser.parse()
        return parser.rows
    }

    // MARK: - SharedStrings Parser

    private func parseSharedStrings(at url: URL) throws -> [String] {
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        let parser = SharedStringsXMLParser()
        let xmlParser = XMLParser(contentsOf: url)!
        xmlParser.delegate = parser
        xmlParser.parse()
        return parser.strings
    }

    enum XLSXError: Error {
        case sheetNotFound
        case unzipFailed
    }
}

// MARK: - SharedStrings XML Parser

private final class SharedStringsXMLParser: NSObject, XMLParserDelegate {
    var strings: [String] = []
    private var currentText = ""
    private var inT = false

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?,
                qualifiedName qName: String?, attributes attributeDict: [String: String] = [:]) {
        if elementName == "t" { inT = true; currentText = "" }
        if elementName == "si" { currentText = "" }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        if inT { currentText += string }
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?,
                qualifiedName qName: String?) {
        if elementName == "t" { inT = false }
        if elementName == "si" { strings.append(currentText) }
    }
}

// MARK: - Cell XML Parser

private final class CellXMLParser: NSObject, XMLParserDelegate {
    let sharedStrings: [String]
    var rows: [[String]] = []

    private var currentRow: [String] = []
    private var currentCellType = ""
    private var currentCellValue = ""
    private var currentColIndex = 0
    private var inV = false
    private var inRow = false

    init(sharedStrings: [String]) {
        self.sharedStrings = sharedStrings
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?,
                qualifiedName qName: String?, attributes attributeDict: [String: String] = [:]) {
        switch elementName {
        case "row":
            inRow = true
            currentRow = []
        case "c":
            currentCellType = attributeDict["t"] ?? ""
            currentCellValue = ""
            let ref = attributeDict["r"] ?? ""
            currentColIndex = columnIndex(from: ref)
        case "v", "t":
            inV = true
        default:
            break
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        if inV { currentCellValue += string }
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?,
                qualifiedName qName: String?) {
        switch elementName {
        case "v", "t":
            inV = false
        case "c":
            let value = resolvedValue()
            while currentRow.count < currentColIndex { currentRow.append("") }
            if currentColIndex < currentRow.count {
                currentRow[currentColIndex] = value
            } else {
                currentRow.append(value)
            }
        case "row":
            inRow = false
            rows.append(currentRow)
        default:
            break
        }
    }

    private func resolvedValue() -> String {
        if currentCellType == "s" {
            let idx = Int(currentCellValue) ?? 0
            return idx < sharedStrings.count ? sharedStrings[idx] : ""
        }
        return currentCellValue
    }

    private func columnIndex(from ref: String) -> Int {
        var col = 0
        for char in ref {
            if char.isLetter {
                col = col * 26 + (Int(char.asciiValue ?? 65) - 64)
            } else { break }
        }
        return col - 1
    }
}
