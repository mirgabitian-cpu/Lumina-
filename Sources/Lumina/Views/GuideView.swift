import SwiftUI

struct GuideView: View {
    private let steps: [(String, String, String)] = [
        ("square.and.arrow.down", "Выберите файл", "В приложении «Файлы» найдите .json, .plist или .tendies, который хотите хранить локально."),
        ("doc.badge.ellipsis", "Запустите проверку", "JSON и plist проверяются как данные. Формат .tendies сохраняется без исполнения. Не импортируйте файлы из неизвестных источников."),
        ("text.magnifyingglass", "Изучите содержимое", "Откройте запись в библиотеке. Текстовые форматы доступны для чтения; содержимое не отправляется на сервер."),
        ("gearshape", "Настройте iPhone штатно", "Для доступных функций используйте приложение «Настройки» и документацию Apple. Lumina не обходит ограничения iOS.")
    ]
    var body: some View {
        NavigationStack {
            ZStack { LuminaBackground(); ScrollView {
                VStack(spacing: 18) {
                    ScreenTitle(title: "Как пользоваться", subtitle: "Всё остаётся на вашем устройстве")
                    ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                        GlassPanel { HStack(alignment: .top, spacing: 14) {
                            ZStack { Circle().fill(LuminaPalette.mint.opacity(0.14)); Image(systemName: step.0).foregroundStyle(LuminaPalette.mint) }
                                .frame(width: 42, height: 42)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(step.1).font(.headline)
                                Text(step.2).font(.subheadline).foregroundStyle(LuminaPalette.muted).fixedSize(horizontal: false, vertical: true)
                            }
                        }.frame(maxWidth: .infinity, alignment: .leading) }
                    }
                    GlassPanel { VStack(alignment: .leading, spacing: 8) {
                        Label("Граница безопасности", systemImage: "checkmark.shield.fill").font(.headline).foregroundStyle(LuminaPalette.mint)
                        Text("Lumina не использует pairing-файлы, VPN-туннели, lockdownd или резервное копирование устройства. Нет эксплойтов, записи системных файлов или функций отката системных изменений.")
                            .font(.subheadline).foregroundStyle(LuminaPalette.muted).fixedSize(horizontal: false, vertical: true)
                    }.frame(maxWidth: .infinity, alignment: .leading) }
                }.padding(.horizontal, 20).padding(.bottom, 28)
            }}.toolbar(.hidden, for: .navigationBar)
        }.preferredColorScheme(.dark)
    }
}
