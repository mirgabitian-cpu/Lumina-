import SwiftUI

struct PresetReference: Identifiable {
    let id: String; let title: String; let detail: String; let symbol: String
}

struct TweaksView: View {
    private let references = [
        PresetReference(id: "wallpaper", title: "Обои и визуальные файлы", detail: "Просмотр и каталогизация локальных файлов", symbol: "photo.on.rectangle"),
        PresetReference(id: "appearance", title: "Внешний вид iOS", detail: "Используйте настройки обоев, экрана блокировки и оформления Apple", symbol: "paintpalette"),
        PresetReference(id: "display", title: "Экран и частота обновления", detail: "Параметры дисплея задаются системой и моделью устройства", symbol: "rectangle.inset.filled"),
        PresetReference(id: "accessibility", title: "Универсальный доступ", detail: "Анимации, прозрачность и другие поддерживаемые настройки iOS", symbol: "figure.wave"),
        PresetReference(id: "privacy", title: "Приватность", detail: "Проверяйте разрешения в Настройки → Конфиденциальность и безопасность", symbol: "hand.raised")
    ]

    var body: some View {
        NavigationStack {
            ZStack { LuminaBackground(); ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Библиотека", subtitle: "Справочник безопасной персонализации")
                    GlassPanel { HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "info.circle.fill").foregroundStyle(LuminaPalette.mint)
                        Text("Это справочные карточки, а не системные патчи. Lumina не обещает включать функции, которые устройство или iOS не поддерживают.")
                            .font(.subheadline).foregroundStyle(LuminaPalette.muted).fixedSize(horizontal: false, vertical: true)
                    }}
                    ForEach(references) { item in
                        GlassPanel { HStack(spacing: 14) {
                            Image(systemName: item.symbol).font(.system(size: 20)).foregroundStyle(LuminaPalette.lilac)
                                .frame(width: 44, height: 44).background(LuminaPalette.lilac.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                            VStack(alignment: .leading, spacing: 5) {
                                Text(item.title).font(.headline)
                                Text(item.detail).font(.caption).foregroundStyle(LuminaPalette.muted).fixedSize(horizontal: false, vertical: true)
                            }
                        }.frame(maxWidth: .infinity, alignment: .leading) }
                    }
                    NavigationLink(destination: LibraryView()) {
                        Label("Импортированные файлы", systemImage: "square.and.arrow.down")
                            .font(.headline).frame(maxWidth: .infinity).padding(15)
                            .background(LuminaPalette.mint, in: RoundedRectangle(cornerRadius: 17)).foregroundStyle(LuminaPalette.ink)
                    }
                }.padding(.horizontal, 20).padding(.bottom, 28)
            }}.toolbar(.hidden, for: .navigationBar)
        }
    }
}
