import Foundation

/// Um bloco de código de um capítulo, nas convenções do mdBook (o livro oficial do Rust usa as
/// mesmas): a linha de abertura diz o que fazer com ele, e linhas que começam com `# ` rodam mas
/// não aparecem.
public struct CodeExample: Sendable, Hashable {
    public enum Mode: Sendable, Hashable {
        /// Compila e roda.
        case run
        /// Compila e roda, mas o erro de compilação é o ponto do exemplo.
        case compileFail
        /// Só para ler: pedaço solto, saída de terminal, pseudocódigo.
        case display
    }

    public let mode: Mode
    /// O que aparece na página.
    public let display: String
    /// O que vai para o compilador: com as linhas escondidas e, sem `fn main`, dentro de uma.
    public let source: String
    public let language: String

    /// `info` é o que vem depois das crases: `rust`, `rust,compile_fail`, `rust,ignore`, `text`.
    public init(info: String, body: String) {
        let tags = info.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
        language = tags.first ?? ""
        let isRust = language == "rust" || language.isEmpty && tags.contains("compile_fail")
        if !isRust || tags.contains("ignore") || tags.contains("no_run") {
            mode = .display
        } else if tags.contains("compile_fail") || tags.contains(where: { $0.hasPrefix("e0") }) {
            mode = .compileFail
        } else {
            mode = .run
        }

        let lines = body.components(separatedBy: "\n")
        guard isRust else {
            display = body
            source = body
            return
        }
        display = lines.filter { !Self.isHidden($0) }.joined(separator: "\n")
        let code = lines.map { line -> String in
            let trimmed = line.drop { $0 == " " }
            if trimmed == "#" { return "" }
            if trimmed.hasPrefix("# ") { return String(line.prefix(line.count - trimmed.count)) + trimmed.dropFirst(2) }
            return line
        }.joined(separator: "\n")
        source = code.contains("fn main") ? code + "\n" : "fn main() {\n" + code + "\n}\n"
    }

    public var runnable: Bool { mode != .display }

    /// `# use std::fmt;` e `#` sozinho são escondidos; `#[derive(Debug)]` e `#!` não.
    static func isHidden(_ line: String) -> Bool {
        let trimmed = line.drop { $0 == " " }
        return trimmed == "#" || trimmed.hasPrefix("# ")
    }
}
