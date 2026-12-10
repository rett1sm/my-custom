import SwiftUI

@main
struct MoiCustomApp: App {
    @StateObject private var store = AppStore()
    var body: some Scene {
        WindowGroup { MainView().environmentObject(store).preferredColorScheme(.dark) }
    }
}

struct Homework: Identifiable, Codable {
    var id = UUID()
    var subject: String
    var detail: String
    var due: Date
    var isDone = false
}

struct Grade: Identifiable, Codable {
    var id = UUID()
    var subject: String
    var value: Int
    var date = Date()
}

@MainActor
final class AppStore: ObservableObject {
    @Published var homework: [Homework] = [] { didSet { save(homework, key: "homework") } }
    @Published var grades: [Grade] = [] { didSet { save(grades, key: "grades") } }

    init() {
        homework = load([Homework].self, key: "homework") ?? [
            Homework(subject: "Математика", detail: "Номер 245, 247", due: Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now),
            Homework(subject: "История", detail: "Прочитать параграф 12", due: Calendar.current.date(byAdding: .day, value: 2, to: .now) ?? .now)
        ]
        grades = load([Grade].self, key: "grades") ?? [
            Grade(subject: "Математика", value: 5), Grade(subject: "Русский язык", value: 4),
            Grade(subject: "История", value: 5)
        ]
    }
    private func save<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) { UserDefaults.standard.set(data, forKey: key) }
    }
    private func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
    var average: Double {
        guard !grades.isEmpty else { return 0 }
        return Double(grades.map(\.value).reduce(0, +)) / Double(grades.count)
    }
}

struct MainView: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        TabView {
            FeedView().tabItem { Label("Главная", systemImage: "square.grid.2x2.fill") }
            ScheduleView().tabItem { Label("Расписание", systemImage: "calendar") }
            HomeworkView().tabItem { Label("Задания", systemImage: "book.closed") }
            GradesView().tabItem { Label("Оценки", systemImage: "star") }
            SettingsView().tabItem { Label("Настройки", systemImage: "gearshape") }
        }
        .tint(.cyan)
    }
}

struct Page<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content
    var body: some View {
        NavigationStack {
            ScrollView { VStack(alignment: .leading, spacing: 16) { content }.padding() }
                .background(Color(red: 0.055, green: 0.065, blue: 0.09))
                .navigationTitle(title)
        }
    }
}

struct Panel<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 10) { content }
            .padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20))
    }
}

struct FeedView: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        Page(title: "Мой Кастом") {
            Panel {
                Text("Привет!").font(.title2.bold())
                Text("Твой личный школьный кабинет").foregroundStyle(.secondary)
                HStack(spacing: 12) {
                    metric("Средний балл", String(format: "%.2f", store.average))
                    metric("Заданий", "\(store.homework.filter { !$0.isDone }.count)")
                }
            }
            Panel {
                Label("Сегодня", systemImage: "sun.max.fill").font(.headline)
                Text("Здесь будут твои заметки и важные события.")
                    .foregroundStyle(.secondary)
            }
            Panel {
                Text("Ближайшие задания").font(.headline)
                ForEach(store.homework.filter { !$0.isDone }.prefix(3)) { item in
                    HStack { Text(item.subject); Spacer(); Text(item.due, style: .date).foregroundStyle(.secondary) }
                }
            }
        }
    }
    func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value).font(.title.bold())
            Text(title).font(.caption).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading)
            .padding(12).background(Color.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
    }
}

struct ScheduleView: View {
    let lessons = [("08:30", "Математика", "Каб. 204"), ("09:25", "Русский язык", "Каб. 118"),
                   ("10:30", "История", "Каб. 302"), ("11:25", "Английский", "Каб. 210"),
                   ("12:20", "Физкультура", "Спортзал")]
    var body: some View {
        Page(title: "Расписание") {
            Text(Date.now.formatted(date: .complete, time: .omitted)).foregroundStyle(.secondary)
            ForEach(Array(lessons.enumerated()), id: \.offset) { _, lesson in
                Panel {
                    HStack {
                        Text(lesson.0).font(.headline.monospacedDigit()).foregroundStyle(.cyan).frame(width: 64, alignment: .leading)
                        VStack(alignment: .leading) {
                            Text(lesson.1).font(.headline)
                            Text(lesson.2).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                }
            }
            Text("Расписание пока демонстрационное — замени его на своё.")
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}

struct HomeworkView: View {
    @EnvironmentObject var store: AppStore
    @State private var showingAdd = false
    var body: some View {
        Page(title: "Домашние задания") {
            HStack {
                Text("Все задания").font(.headline)
                Spacer()
                Button { showingAdd = true } label: { Label("Добавить", systemImage: "plus") }
            }
            ForEach(store.homework) { item in
                Panel {
                    HStack(alignment: .top) {
                        Button { toggle(item) } label: {
                            Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                                .font(.title2).foregroundStyle(item.isDone ? .green : .cyan)
                        }
                        VStack(alignment: .leading, spacing: 5) {
                            Text(item.subject).font(.headline)
                            Text(item.detail).foregroundStyle(.secondary)
                            Text("До: " + item.due.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                }
            }
        }
        .sheet(isPresented: $showingAdd) { AddHomeworkView().environmentObject(store) }
    }
    func toggle(_ item: Homework) {
        guard let i = store.homework.firstIndex(where: { $0.id == item.id }) else { return }
        store.homework[i].isDone.toggle()
    }
}

struct AddHomeworkView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    @State private var subject = ""
    @State private var detail = ""
    @State private var due = Date()
    var body: some View {
        NavigationStack {
            Form {
                TextField("Предмет", text: $subject)
                TextField("Что задали", text: $detail)
                DatePicker("Срок", selection: $due, displayedComponents: .date)
            }
            .navigationTitle("Новое задание")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        store.homework.append(Homework(subject: subject, detail: detail, due: due))
                        dismiss()
                    }.disabled(subject.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }.preferredColorScheme(.dark)
    }
}

struct GradesView: View {
    @EnvironmentObject var store: AppStore
    @State private var showingAdd = false
    var body: some View {
        Page(title: "Оценки") {
            Panel {
                Text("Средний балл").foregroundStyle(.secondary)
                Text(String(format: "%.2f", store.average)).font(.system(size: 42, weight: .bold))
            }
            HStack {
                Text("Журнал").font(.headline)
                Spacer()
                Button { showingAdd = true } label: { Label("Добавить", systemImage: "plus") }
            }
            ForEach(store.grades) { grade in
                Panel {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(grade.subject).font(.headline)
                            Text(grade.date, style: .date).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\(grade.value)").font(.title.bold()).foregroundStyle(grade.value >= 4 ? .green : .orange)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAdd) { AddGradeView().environmentObject(store) }
    }
}

struct AddGradeView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    @State private var subject = ""
    @State private var value = 5
    var body: some View {
        NavigationStack {
            Form {
                TextField("Предмет", text: $subject)
                Picker("Оценка", selection: $value) { ForEach(2...5, id: \.self) { Text("\($0)").tag($0) } }
            }
            .navigationTitle("Новая оценка")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        store.grades.append(Grade(subject: subject, value: value))
                        dismiss()
                    }.disabled(subject.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }.preferredColorScheme(.dark)
    }
}

struct SettingsView: View {
    @AppStorage("notificationsEnabled") private var notificationsEnabled = false
    var body: some View {
        Page(title: "Настройки") {
            Panel {
                Label("Мой Кастом", systemImage: "sparkles").font(.title2.bold())
                Text("Личный школьный органайзер").foregroundStyle(.secondary)
                Toggle("Напоминания", isOn: $notificationsEnabled)
            }
            Panel {
                Text("Данные хранятся локально на этом устройстве.")
                Text("Версия 1.0").font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}
