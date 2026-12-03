import Foundation

/// Tiny in-app localization. English is the source and default language;
/// the user can switch to Russian in the window (stored in UserDefaults "lang").
enum Lang: String, CaseIterable, Identifiable {
    case en, ru
    var id: String { rawValue }
    var title: String { self == .en ? "English" : "Русский" }
}

struct L10n {
    let lang: Lang

    /// Translates an English UI string. `%@` placeholders are filled in order.
    func callAsFunction(_ en: String, _ args: CVarArg...) -> String {
        let format = lang == .ru ? (Self.ru[en] ?? en) : en
        return args.isEmpty ? format : String(format: format, arguments: args)
    }

    private static let ru: [String: String] = [
        "Tape": "Лента",
        "Font": "Шрифт",
        "System": "Системный",
        "Bold": "Жирный",
        "Auto size": "Авторазмер",
        "Alignment": "Выравнивание",
        "Left": "Слева",
        "Center": "Центр",
        "Right": "Справа",
        "Margins: %@ mm": "Поля: %@ мм",
        "Length: auto": "Длина: авто",
        "Length: %@ mm": "Длина: %@ мм",
        "Rotate 180°": "Перевернуть на 180°",
        "Preview · %@ mm + printer margins": "Превью · %@ мм + поля принтера",
        "Printer": "Принтер",
        "Copies: %@": "Копий: %@",
        "Print": "Печать",
        "Language": "Язык",
        "Sent": "Отправлено",
        "Error: %@": "Ошибка: %@",
        "mm": "мм",
        "Choose…": "Выбрать…",
        "Choose": "Выбрать",
        "↑ ↓ to browse, Return to choose": "↑ ↓ — листать, Return — выбрать",
    ]
}
