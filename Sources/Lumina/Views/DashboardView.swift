import SwiftUI
import UIKit

struct DashboardView: View {
    @EnvironmentObject private var library: ImportLibrary
    @State private var showGuide = false

    var body: some View {
        NavigationStack {
            ZStack { LuminaBackground(); ScrollView {
                VStack(spacing: 18) {
                    ScreenTitle(title: "Lumina", subtitle: "Личная библиотека визуальных файлов")
                    GlassPanel {
                        HStack(alignment: .top, spacing: 14) {
                            Image(systemName: "eye")
                                .font(.system(size: 22, weight: .medium)).foregroundStyle(LuminaPalette.mint)
                                .frame(width: 48, height: 48).background(LuminaPalette.mint.opacity(0.12), in: RoundedRectangle(cornerRadius: 15))
                            VStack(alignment: .leading, spacing: 7) {
                                Text("Только чтение").font(.headline)
                                Text("Lumina проверяет и хранит выбранные файлы. Она не меняет iOS и не подключается к системным службам.")
                                    .font(.subheadline).foregroundStyle(LuminaPalette.muted).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    HStack(spacing: 12) {
                        MetricTile(value: "\(library.artifacts.count)", label: "файлов", icon: "doc")
                        MetricTile(value: "Локально", label: "хранение", icon: "lock.shield")
                    }
                    GlassPanel {
                        VStack(alignment: .leading, spacing: 14) {
                            Label("Состояние устройства", systemImage: "iphone").font(.headline)
                            StatusLine(label: "Модель", value: DeviceInfo.modelName)
                            StatusLine(label: "Версия iOS", value: DeviceInfo.osVersion)
                            StatusLine(label: "Системное подключение", value: "Не используется", color: LuminaPalette.mint)
                            StatusLine(label: "Импорт", value: "JSON · plist · .tendies", color: LuminaPalette.lilac)
                        }
                    }
                    LuminaFileImporter()
                    Button { showGuide = true } label: {
                        HStack { Text("Как пользоваться Lumina"); Spacer(); Image(systemName: "arrow.up.right") }
                            .font(.subheadline.weight(.medium)).foregroundStyle(.white).padding(16)
                            .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 16))
                    }.sheet(isPresented: $showGuide) { GuideView().presentationDetents([.large]) }
                    Text("Совместимость зависит от формата файла. Импорт не применяет изменения.")
                        .font(.caption).foregroundStyle(LuminaPalette.muted).frame(maxWidth: .infinity, alignment: .leading)
                }.padding(.horizontal, 20).padding(.bottom, 30)
            }}
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

private struct MetricTile: View {
    let value: String; let label: String; let icon: String
    var body: some View {
        GlassPanel { VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon).foregroundStyle(LuminaPalette.lilac)
            Text(value).font(.title3.weight(.semibold))
            Text(label).font(.caption).foregroundStyle(LuminaPalette.muted)
        }.frame(maxWidth: .infinity, alignment: .leading) }
    }
}

private struct StatusLine: View {
    let label: String; let value: String; var color: Color = LuminaPalette.muted
    var body: some View { HStack { Text(label).font(.subheadline).foregroundStyle(LuminaPalette.muted); Spacer(minLength: 8); Text(value).font(.subheadline.weight(.medium)).foregroundStyle(color).multilineTextAlignment(.trailing) } }
}

enum DeviceInfo {
    static var modelName: String { UIDevice.current.model }
    static var osVersion: String { "iOS \(UIDevice.current.systemVersion)" }
}
