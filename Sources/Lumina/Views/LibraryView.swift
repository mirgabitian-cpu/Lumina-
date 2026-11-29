import SwiftUI

struct LibraryView: View {
    @EnvironmentObject private var library: ImportLibrary
    @EnvironmentObject private var console: ConsoleStore
    @State private var selected: ImportedArtifact?
    @State private var showConsole = false

    var body: some View {
        NavigationStack {
            ZStack { LuminaBackground(); ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Файлы", subtitle: "Локальная библиотека · только просмотр")
                    LuminaFileImporter()
                    if library.artifacts.isEmpty {
                        GlassPanel { VStack(spacing: 12) {
                            Image(systemName: "doc.badge.plus").font(.system(size: 34)).foregroundStyle(LuminaPalette.mint)
                            Text("Библиотека пока пуста").font(.headline)
                            Text("Выберите JSON, plist или .tendies в приложении «Файлы». Lumina проверит формат и сохранит копию на устройстве.")
                                .font(.subheadline).foregroundStyle(LuminaPalette.muted).multilineTextAlignment(.center)
                        }.frame(maxWidth: .infinity).padding(.vertical, 12) }
                    } else {
                        ForEach(library.artifacts) { item in
                            Button { selected = item } label: { ArtifactRow(item: item) }
                                .buttonStyle(.plain).contextMenu {
                                    Button(role: .destructive) { library.remove(item); console.log("Удалён файл: \(item.name)", level: .warning) } label: { Label("Удалить копию", systemImage: "trash") }
                                }
                        }
                    }
                    GlassPanel {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack { Text("Журнал").font(.headline); Spacer(); Button(showConsole ? "Скрыть" : "Показать") { showConsole.toggle() }.font(.caption) }
                            if showConsole {
                                ForEach(console.entries.prefix(12)) { entry in
                                    HStack(alignment: .top, spacing: 8) {
                                        Circle().fill(entry.level == .success ? LuminaPalette.mint : entry.level == .warning ? .orange : LuminaPalette.lilac).frame(width: 6, height: 6).padding(.top, 5)
                                        Text(entry.message).font(.caption).foregroundStyle(LuminaPalette.muted).frame(maxWidth: .infinity, alignment: .leading)
                                        Text(entry.date, style: .time).font(.caption2).foregroundStyle(LuminaPalette.muted.opacity(0.7))
                                    }
                                }
                            }
                        }.frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Text("Файлы открываются только для чтения. Применение конфигураций к iOS недоступно.")
                        .font(.caption).foregroundStyle(LuminaPalette.muted).frame(maxWidth: .infinity, alignment: .leading)
                }.padding(.horizontal, 20).padding(.bottom, 30)
            }}.toolbar(.hidden, for: .navigationBar)
                .sheet(item: $selected) { item in ArtifactDetailView(item: item).environmentObject(library) }
                .onChange(of: library.latestNotice) { _, notice in if let notice { console.log(notice); library.clearNotice() } }
        }
    }
}

private struct ArtifactRow: View {
    let item: ImportedArtifact
    var body: some View { GlassPanel {
        HStack(spacing: 13) {
            Image(systemName: item.kind == .tendies ? "sparkles.rectangle.stack" : "curlybraces")
                .font(.system(size: 18)).foregroundStyle(LuminaPalette.mint).frame(width: 42, height: 42)
                .background(LuminaPalette.mint.opacity(0.1), in: RoundedRectangle(cornerRadius: 13))
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name).font(.subheadline.weight(.semibold)).lineLimit(1)
                Text("\(item.kind.rawValue) · \(ByteCountFormatter.string(fromByteCount: Int64(item.byteCount), countStyle: .file))")
                    .font(.caption2).foregroundStyle(LuminaPalette.muted)
                Text(item.summary).font(.caption2).foregroundStyle(LuminaPalette.mint.opacity(0.9)).lineLimit(2)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(LuminaPalette.muted)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }}
}

private struct ArtifactDetailView: View {
    @EnvironmentObject private var library: ImportLibrary
    @Environment(\.dismiss) private var dismiss
    let item: ImportedArtifact
    var body: some View {
        NavigationStack {
            ZStack { LuminaBackground(); ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    GlassPanel { VStack(alignment: .leading, spacing: 10) {
                        Label("Локальная копия", systemImage: "lock.fill").font(.headline).foregroundStyle(LuminaPalette.mint)
                        Text(item.name).font(.title3.weight(.semibold)).textSelection(.enabled)
                        Text(item.summary).font(.subheadline).foregroundStyle(LuminaPalette.muted)
                        Text("Добавлен \(item.importedAt.formatted(date: .long, time: .shortened))")
                            .font(.caption).foregroundStyle(LuminaPalette.muted)
                    }.frame(maxWidth: .infinity, alignment: .leading) }
                    if let text = library.previewText(for: item) {
                        Text("Содержимое").font(.headline)
                        ScrollView(.horizontal) { Text(text).font(.system(size: 11, design: .monospaced)).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading).padding(14) }
                            .background(.black.opacity(0.34), in: RoundedRectangle(cornerRadius: 16))
                    } else {
                        GlassPanel { Text("Предпросмотр содержимого недоступен для этого формата. Файл сохранён, но не исполняется и не отправляется в систему.")
                            .font(.subheadline).foregroundStyle(LuminaPalette.muted).frame(maxWidth: .infinity, alignment: .leading) }
                    }
                }.padding(20)
            }}.navigationTitle("Подробности").navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Готово") { dismiss() } } }
        }.preferredColorScheme(.dark)
    }
}
