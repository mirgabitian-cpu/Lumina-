import Foundation
import Combine

@MainActor
final class ImportLibrary: ObservableObject {
    @Published private(set) var artifacts: [ImportedArtifact] = []
    @Published var latestNotice: String?

    private let folderName = "LuminaImports"
    private let indexName = "library-index.json"

    init() { loadIndex() }

    func importFile(from sourceURL: URL) {
        let didAccess = sourceURL.startAccessingSecurityScopedResource()
        defer { if didAccess { sourceURL.stopAccessingSecurityScopedResource() } }

        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: sourceURL.path)
            let fileSize = (attributes[.size] as? NSNumber)?.intValue ?? 0
            guard fileSize <= 20 * 1024 * 1024 else { throw ImportError.fileTooLarge }
            let data = try Data(contentsOf: sourceURL, options: [.mappedIfSafe])
            let (kind, summary) = try ArtifactInspection.inspect(url: sourceURL, data: data)
            let directory = try importsDirectory()
            let safeName = Self.safeFilename(sourceURL.lastPathComponent)
            let destination = directory.appendingPathComponent("\(UUID().uuidString)-\(safeName)")
            try data.write(to: destination, options: [.atomic, .completeFileProtectionUnlessOpen])

            let item = ImportedArtifact(name: sourceURL.lastPathComponent, kind: kind, byteCount: data.count,
                                        relativePath: destination.lastPathComponent, summary: summary)
            artifacts.insert(item, at: 0)
            saveIndex()
            latestNotice = "Импортировано: \(item.name)"
        } catch {
            latestNotice = "Не удалось импортировать: \(error.localizedDescription)"
        }
    }

    func remove(_ item: ImportedArtifact) {
        do {
            try FileManager.default.removeItem(at: importsDirectory().appendingPathComponent(item.relativePath))
            artifacts.removeAll { $0.id == item.id }
            saveIndex()
            latestNotice = "Файл удалён из библиотеки"
        } catch {
            latestNotice = "Не удалось удалить файл: \(error.localizedDescription)"
        }
    }

    func previewText(for item: ImportedArtifact) -> String? {
        guard item.kind == .json || item.kind == .propertyList,
              let data = try? Data(contentsOf: importsURL().appendingPathComponent(item.relativePath)) else { return nil }
        if item.kind == .json,
           let object = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]),
           let pretty = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]) {
            return String(data: pretty, encoding: .utf8)
        }
        if let object = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
           let pretty = try? PropertyListSerialization.data(fromPropertyList: object, format: .xml, options: 0) {
            return String(data: pretty, encoding: .utf8)
        }
        return nil
    }

    func clearNotice() { latestNotice = nil }

    private func importsURL() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(folderName, isDirectory: true)
    }

    private func importsDirectory() throws -> URL {
        let url = importsURL()
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private func loadIndex() {
        guard let data = try? Data(contentsOf: importsURL().appendingPathComponent(indexName)),
              let decoded = try? JSONDecoder().decode([ImportedArtifact].self, from: data) else { return }
        artifacts = decoded.filter { FileManager.default.fileExists(atPath: importsURL().appendingPathComponent($0.relativePath).path) }
    }

    private func saveIndex() {
        guard let data = try? JSONEncoder().encode(artifacts), let directory = try? importsDirectory() else { return }
        try? data.write(to: directory.appendingPathComponent(indexName), options: [.atomic, .completeFileProtectionUnlessOpen])
    }

    private enum ImportError: LocalizedError {
        case fileTooLarge
        var errorDescription: String? {
            switch self {
            case .fileTooLarge: return "Файл превышает лимит 20 МБ."
            }
        }
    }

    private static func safeFilename(_ name: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "._-"))
        let sanitized = String(name.unicodeScalars.map { allowed.contains($0) ? Character($0) : "_" })
        return sanitized.isEmpty ? "imported-file" : sanitized
    }
}
