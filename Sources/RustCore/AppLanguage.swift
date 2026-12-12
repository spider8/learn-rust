import Foundation

/// O idioma do app e do curso. Cada um tem a sua pasta de conteúdo (`Resources/en`,
/// `Resources/pt`) e o seu arquivo de progresso.
public enum AppLanguage: String, CaseIterable, Codable, Sendable, Identifiable {
    case en
    case pt

    public var id: String { rawValue }

    /// Sempre no próprio idioma, para quem não lê o outro achar o seu no menu.
    public var displayName: String {
        switch self {
        case .en: "English"
        case .pt: "Português (Brasil)"
        }
    }

    public var locale: Locale {
        switch self {
        case .en: Locale(identifier: "en_US")
        case .pt: Locale(identifier: "pt_BR")
        }
    }

    /// Chave do UserDefaults com a escolha do usuário.
    public static let storageKey = "appLanguage"

    /// `-lang en|pt` na linha de comando vale só para aquela execução; depois, a escolha gravada;
    /// sem ela, o primeiro idioma preferido do macOS (qualquer `pt` vira português, o resto inglês).
    public static func resolve(defaults: UserDefaults = .standard, preferred: [String] = Locale.preferredLanguages) -> AppLanguage {
        if let forced = defaults.string(forKey: "lang").flatMap({ AppLanguage(rawValue: $0.lowercased()) }) {
            return forced
        }
        if let saved = defaults.string(forKey: storageKey).flatMap({ AppLanguage(rawValue: $0.lowercased()) }) {
            return saved
        }
        return preferred.first.map(systemDefault(for:)) ?? .en
    }

    /// `pt-BR`, `pt-PT`, `pt` → português; qualquer outro → inglês.
    public static func systemDefault(for identifier: String) -> AppLanguage {
        Locale(identifier: identifier).language.languageCode?.identifier == "pt" ? .pt : .en
    }

    public func t(_ en: String, _ pt: String) -> String {
        self == .pt ? pt : en
    }
}
