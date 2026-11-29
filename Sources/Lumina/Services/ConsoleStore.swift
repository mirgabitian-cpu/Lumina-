import Foundation
import Combine

struct ConsoleEntry: Identifiable {
    let id = UUID()
    let date = Date()
    let message: String
    let level: Level
    enum Level { case info, success, warning }
}

@MainActor
final class ConsoleStore: ObservableObject {
    @Published private(set) var entries: [ConsoleEntry] = [ConsoleEntry(message: "Lumina готова. Режим: локальный просмотр.", level: .info)]
    func log(_ message: String, level: ConsoleEntry.Level = .info) {
        entries.insert(ConsoleEntry(message: message, level: level), at: 0)
        if entries.count > 100 { entries.removeLast() }
    }
}
