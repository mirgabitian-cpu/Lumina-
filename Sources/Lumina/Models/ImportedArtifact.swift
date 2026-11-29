import Foundation

struct ImportedArtifact: Identifiable, Codable, Hashable {
    enum Kind: String, Codable {
        case tendies = ".tendies"
        case propertyList = ".plist"
        case json = ".json"
        case other = "Файл"
    }

    let id: UUID
    var name: String
    var kind: Kind
    var byteCount: Int
    var importedAt: Date
    var relativePath: String
    var summary: String

    init(id: UUID = UUID(), name: String, kind: Kind, byteCount: Int, importedAt: Date = .now, relativePath: String, summary: String) {
        self.id = id
        self.name = name
        self.kind = kind
        self.byteCount = byteCount
        self.importedAt = importedAt
        self.relativePath = relativePath
        self.summary = summary
    }
}

enum ArtifactInspection {
    static func inspect(url: URL, data: Data) throws -> (ImportedArtifact.Kind, String) {
        switch url.pathExtension.lowercased() {
        case "json":
            let object = try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
            let summary = describe(object)
            return (.json, "Корректный JSON · \(summary)")
        case "plist":
            _ = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
            return (.propertyList, "Корректный plist · \(ByteCountFormatter.string(fromByteCount: Int64(data.count), countStyle: .file))")
        case "tendies":
            guard !data.isEmpty else { throw InspectionError.emptyFile }
            return (.tendies, "Файл сохранён для просмотра; формат не исполняется")
        default:
            return (.other, "Сохранён как обычный файл; содержимое не исполняется")
        }
    }

    private static func describe(_ value: Any) -> String {
        if let dictionary = value as? [String: Any] { return "\(dictionary.count) ключей в корне" }
        if let array = value as? [Any] { return "\(array.count) элементов" }
        return "корректный документ"
    }

    enum InspectionError: LocalizedError {
        case emptyFile
        var errorDescription: String? { "Файл пустой и не может быть проверен." }
    }
}
