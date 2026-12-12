import SwiftUI

@main
struct RettogramApp: App {
    var body: some Scene {
        WindowGroup {
            RettogramRootView()
                .preferredColorScheme(.dark)
        }
    }
}

private enum RettogramStyle {
    static let background = Color(red: 0.035, green: 0.035, blue: 0.045)
    static let panel = Color(red: 0.095, green: 0.085, blue: 0.095)
    static let red = Color(red: 1.0, green: 0.12, blue: 0.22)
    static let muted = Color.white.opacity(0.58)
}

private struct RettogramRootView: View {
    var body: some View {
        TabView {
            ChatsView()
                .tabItem { Label("Чаты", systemImage: "bubble.left.and.bubble.right.fill") }
            ChannelFeedView()
                .tabItem { Label("Каналы", systemImage: "dot.radiowaves.left.and.right") }
            RettogramSettingsView()
                .tabItem { Label("Rettogram", systemImage: "gearshape.fill") }
        }
        .tint(RettogramStyle.red)
        .background(RettogramStyle.background)
    }
}

private struct ChatsView: View {
    private struct DemoChat: Identifiable {
        let id: String
        let title: String
        let subtitle: String
        let symbol: String
    }

    private let examples = [
        DemoChat(id: "saved", title: "Избранное", subtitle: "Заметки и сохранённые сообщения", symbol: "bookmark.fill"),
        DemoChat(id: "friends", title: "Друзья", subtitle: "Последнее сообщение появится здесь", symbol: "person.2.fill"),
        DemoChat(id: "music", title: "Музыка", subtitle: "Плейлисты и аудио", symbol: "music.note")
    ]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 12) {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(RettogramStyle.red)
                            .frame(width: 56, height: 56)
                            .background(RettogramStyle.red.opacity(0.13), in: RoundedRectangle(cornerRadius: 17))
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Rettogram").font(.title2.bold())
                            Text("Больше контроля. Твой стиль.")
                                .font(.caption).foregroundStyle(RettogramStyle.muted)
                        }
                    }
                    .listRowBackground(RettogramStyle.panel)
                }
                Section("Демо-чаты") {
                    ForEach(examples) { item in
                        Label {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.title)
                                Text(item.subtitle).font(.caption).foregroundStyle(RettogramStyle.muted)
                            }
                        } icon: {
                            Image(systemName: item.symbol).foregroundStyle(RettogramStyle.red)
                        }
                        .listRowBackground(RettogramStyle.panel)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(RettogramStyle.background)
            .navigationTitle("Сообщения")
        }
    }
}

private struct ChannelFeedView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "Лента каналов",
                systemImage: "dot.radiowaves.left.and.right",
                description: Text("Здесь появится лента последних постов выбранных каналов после подключения Telegram.")
            )
            .background(RettogramStyle.background)
            .navigationTitle("Каналы")
        }
    }
}

private struct RettogramSettingsView: View {
    @AppStorage("rettogramGhostMode") private var ghostMode = false
    @AppStorage("rettogramRedAccent") private var redAccent = true
    @AppStorage("rettogramDeletedArchive") private var deletedArchive = true

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 14) {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundStyle(RettogramStyle.red)
                            .frame(width: 62, height: 62)
                            .background(RettogramStyle.red.opacity(0.14), in: RoundedRectangle(cornerRadius: 18))
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Rettogram").font(.title2.bold())
                            Text("BLACK • RED • v0.1 prototype")
                                .font(.caption).foregroundStyle(RettogramStyle.muted)
                        }
                    }
                    .padding(.vertical, 8)
                    .listRowBackground(RettogramStyle.panel)
                }

                Section("Приватность") {
                    Toggle("Режим призрака", isOn: $ghostMode)
                    Toggle("Локальный архив удалённых", isOn: $deletedArchive)
                    Text("Архив может сохранять только сообщения, уже полученные этим устройством. Он не восстанавливает сообщения с чужих устройств и ещё не доставленные сообщения.")
                        .font(.caption).foregroundStyle(RettogramStyle.muted)
                }
                .listRowBackground(RettogramStyle.panel)

                Section("Оформление") {
                    Toggle("Красный акцент", isOn: $redAccent)
                    NavigationLink("Темы и цвета") { FeaturePlaceholder(title: "Темы и цвета", detail: "Редактор оформления будет добавлен следующим этапом.") }
                    NavigationLink("Шрифты и анимации") { FeaturePlaceholder(title: "Шрифты и анимации", detail: "Настройки типографики и анимаций.") }
                    NavigationLink("Иконка Rettogram") { FeaturePlaceholder(title: "Иконка Rettogram", detail: "Выбор альтернативной иконки приложения.") }
                }
                .listRowBackground(RettogramStyle.panel)

                Section("Инструменты") {
                    NavigationLink("Material Music Player") { FeaturePlaceholder(title: "Material Music Player", detail: "Интерфейс плеера и управление очередью.") }
                    NavigationLink("Стикеры и эмодзи") { FeaturePlaceholder(title: "Стикеры и эмодзи", detail: "Управление наборами и избранным.") }
                    NavigationLink("Аккаунты") { FeaturePlaceholder(title: "Аккаунты", detail: "Переключение аккаунтов в пределах поддерживаемых Telegram ограничений.") }
                    NavigationLink("Бейдж Rettogram") { FeaturePlaceholder(title: "Бейдж Rettogram", detail: "Фирменный локальный бейдж клиента.") }
                }
                .listRowBackground(RettogramStyle.panel)

                Section {
                    Text("Это пока интерфейсный прототип. Подключение Telegram, вход, синхронизация и сетевые функции ещё не реализованы.")
                        .font(.caption).foregroundStyle(RettogramStyle.muted)
                }
                .listRowBackground(RettogramStyle.panel)
            }
            .scrollContentBackground(.hidden)
            .background(RettogramStyle.background)
            .navigationTitle("Rettogram")
        }
    }
}

private struct FeaturePlaceholder: View {
    let title: String
    let detail: String

    var body: some View {
        List {
            Text(detail).foregroundStyle(RettogramStyle.muted)
        }
        .scrollContentBackground(.hidden)
        .background(RettogramStyle.background)
        .navigationTitle(title)
    }
}
