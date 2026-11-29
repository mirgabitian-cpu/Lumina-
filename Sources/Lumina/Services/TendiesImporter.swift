import SwiftUI
import UniformTypeIdentifiers

struct LuminaFileImporter: View {
    @EnvironmentObject private var library: ImportLibrary
    @EnvironmentObject private var console: ConsoleStore
    @State private var isImporterPresented = false

    var body: some View {
        Button { isImporterPresented = true } label: {
            Label("Импортировать файл", systemImage: "plus")
                .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 15)
                .background(LuminaPalette.mint, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                .foregroundStyle(LuminaPalette.ink)
        }
        .fileImporter(isPresented: $isImporterPresented,
                      allowedContentTypes: [.json, .propertyList, UTType(filenameExtension: "tendies") ?? .data, .data],
                      allowsMultipleSelection: true) { result in
            switch result {
            case .success(let urls):
                urls.forEach { library.importFile(from: $0) }
                console.log("Импортировано файлов: \(urls.count)", level: .success)
            case .failure(let error):
                console.log("Импорт отменён или завершился ошибкой: \(error.localizedDescription)", level: .warning)
            }
        }
    }
}
