import SwiftUI

final class I18n: ObservableObject {
    static let shared = I18n()
    static let supported = languageOptions(Bundle.main.localizations)

    static func languageOptions(_ codes: [String]) -> [String] {
        Set(codes).subtracting(["Base", "system"]).sorted()
    }

    static func resolve(_ selection: String, preferred: [String], available: [String]) -> String {
        if selection != "system" { return available.contains(selection) ? selection : "en" }
        guard let first = preferred.first else { return "en" }
        let parts = first.replacingOccurrences(of:"_",with:"-").split(separator:"-").map { $0.lowercased() }
        guard let language = parts.first else { return "en" }
        if language == "zh" {
            let traditional = parts.contains("hant") || (!parts.contains("hans") && !Set(parts).isDisjoint(with:["tw","hk","mo"]))
            let script = traditional ? "zh-Hant" : "zh-Hans"
            if available.contains(script) { return script }
        }
        if available.contains(first) { return first }
        if available.contains(language) { return language }
        if language == "pt", available.contains("pt-BR") { return "pt-BR" }
        return "en"
    }
    static func displayName(_ code: String) -> String {
        let locale = Locale(identifier:code)
        let name = locale.localizedString(forIdentifier:code) ?? code
        return name.prefix(1).uppercased(with:locale) + name.dropFirst()
    }
    static var code: String { shared.locale }
    private(set) var locale = "en"
    private var table: [String:String] = [:]
    @Published var selection: String {
        didSet {
            UserDefaults.standard.set(selection,forKey:"language")
            reload()
        }
    }
    init() {
        selection = UserDefaults.standard.string(forKey:"language") ?? "system"
        reload()
    }
    func reload() {
        locale = Self.resolve(selection,preferred:Locale.preferredLanguages,available:Self.supported)
        guard let url = Bundle.main.resourceURL?.appendingPathComponent(locale + ".lproj/Localizable.strings"),
              let data = try? Data(contentsOf:url),
              let entries = try? PropertyListSerialization.propertyList(from:data,format:nil) as? [String:String]
        else { table = [:]; return }
        table = entries
    }
    func text(_ key: String) -> String { table[key] ?? key }
}

// Английский текст служит ключом и резервным значением. K хранит ключ до показа.
func K(_ key: String) -> String { key }
func L(_ key: String, _ arguments: CustomStringConvertible...) -> String {
    var value = I18n.shared.text(key)
    for (index,argument) in arguments.enumerated() {
        value = value.replacingOccurrences(of:"{\(index)}",with:argument.description)
    }
    return value
}
