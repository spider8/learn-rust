import Foundation

/// Um capítulo: texto para ler, com exemplos que rodam, e os exercícios que praticam o que ele
/// ensina.
public struct Chapter: Identifiable, Hashable, Sendable {
    public let id: String
    public let number: Int
    public let title: String
    /// A abertura, em itálico abaixo do título.
    public let summary: String
    /// Markdown: `##`, listas com `- `, `> ` para notas e blocos de código.
    public let text: String
    public let exercises: [Exercise]
}

/// Um exercício: um arquivo Rust para o aluno completar até os testes passarem.
public struct Exercise: Identifiable, Hashable, Sendable {
    /// O nome da pasta, que também nomeia o arquivo do aluno: `variaveis1` → `variaveis1.rs`.
    public let id: String
    public let chapter: String
    public let title: String
    public let concept: String
    public let kind: Kind
    /// O enunciado em Markdown.
    public let summary: String
    public let hints: [String]
    public let starter: String
    public let solution: String
    /// O módulo de testes: começa com `use super::*;` e tem um `#[test]` por caso.
    public let tests: String
    public let testCases: [TestCase]

    public enum Kind: String, Sendable, Decodable {
        /// O código não compila; o aluno conserta.
        case fix
        /// O aluno escreve o corpo das funções.
        case write

        public var label: String {
            switch self {
            case .fix: "Faça compilar"
            case .write: "Implemente"
            }
        }
    }

    public var fileName: String { id + ".rs" }
}

/// Um `#[test]` do módulo de testes, com o nome legível tirado do comentário `///` acima dele.
public struct TestCase: Hashable, Sendable {
    /// O nome da função: `dobra_positivo`.
    public let function: String
    /// "Dobra um número positivo"; sem comentário, o nome da função com espaços.
    public let title: String

    /// Os testes do arquivo, na ordem em que aparecem.
    public static func parse(_ tests: String) -> [TestCase] {
        var out: [TestCase] = []
        var doc: [String] = []
        var sawTestAttribute = false
        for raw in tests.split(separator: "\n", omittingEmptySubsequences: false) {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("///") {
                doc.append(line.dropFirst(3).trimmingCharacters(in: .whitespaces))
            } else if line.hasPrefix("#[test]") {
                sawTestAttribute = true
            } else if line.hasPrefix("#[") {
                continue
            } else if sawTestAttribute, let match = line.firstMatch(of: /^fn\s+([A-Za-z_][A-Za-z0-9_]*)/) {
                let name = String(match.output.1)
                let title = doc.isEmpty ? name.replacingOccurrences(of: "_", with: " ") : doc.joined(separator: " ")
                out.append(TestCase(function: name, title: title))
                doc = []
                sawTestAttribute = false
            } else if !line.isEmpty {
                doc = []
                sawTestAttribute = false
            }
        }
        return out
    }
}

public struct Course: Sendable {
    public let chapters: [Chapter]

    public var exercises: [Exercise] { chapters.flatMap(\.exercises) }

    public func chapter(id: String) -> Chapter? { chapters.first { $0.id == id } }
    public func exercise(id: String) -> Exercise? { exercises.first { $0.id == id } }

    public func next(after exercise: Exercise) -> Exercise? {
        let all = exercises
        guard let i = all.firstIndex(of: exercise), i + 1 < all.count else { return nil }
        return all[i + 1]
    }

    public func previous(before exercise: Exercise) -> Exercise? {
        let all = exercises
        guard let i = all.firstIndex(of: exercise), i > 0 else { return nil }
        return all[i - 1]
    }

    /// Lê `chapters/index.json`, um `<id>.md` por capítulo, e a pasta `exercises/<id>` de cada
    /// exercício que o índice cita.
    public static func load(from resources: URL) throws -> Course {
        let chapters = resources.appendingPathComponent("chapters")
        let index = try JSONDecoder().decode([ChapterEntry].self, from: Data(contentsOf: chapters.appendingPathComponent("index.json")))
        let exercises = resources.appendingPathComponent("exercises")
        return Course(chapters: try index.enumerated().map { i, entry in
            Chapter(
                id: entry.id,
                number: i + 1,
                title: entry.title,
                summary: entry.summary,
                text: try String(contentsOf: chapters.appendingPathComponent(entry.id + ".md"), encoding: .utf8),
                exercises: try entry.exercises.map { try loadExercise($0, chapter: entry.id, from: exercises) }
            )
        })
    }

    static func loadExercise(_ id: String, chapter: String, from folder: URL) throws -> Exercise {
        let dir = folder.appendingPathComponent(id)
        func read(_ name: String) throws -> String {
            try String(contentsOf: dir.appendingPathComponent(name), encoding: .utf8)
        }
        let meta = try JSONDecoder().decode(ExerciseMeta.self, from: Data(contentsOf: dir.appendingPathComponent("exercise.json")))
        let tests = try read("tests.rs")
        let cases = TestCase.parse(tests)
        guard !cases.isEmpty else { throw LoadError.noTests(id) }
        return Exercise(
            id: id,
            chapter: chapter,
            title: meta.title,
            concept: meta.concept,
            kind: meta.kind,
            summary: meta.summary,
            hints: meta.hints,
            starter: try read("starter.rs"),
            solution: try read("solution.rs"),
            tests: tests,
            testCases: cases
        )
    }

    public enum LoadError: Error {
        case noTests(String)
    }

    private struct ChapterEntry: Decodable {
        let id: String
        let title: String
        let summary: String
        let exercises: [String]
    }

    private struct ExerciseMeta: Decodable {
        let title: String
        let concept: String
        let kind: Exercise.Kind
        let summary: String
        let hints: [String]
    }

    /// `Contents/Resources` no app montado; a pasta `Resources` do pacote nos testes e no
    /// `swift run`.
    public static var resourceDirectory: URL {
        let bundled = Bundle.main.resourceURL
        if let bundled, FileManager.default.fileExists(atPath: bundled.appendingPathComponent("chapters").path) {
            return bundled
        }
        var dir = URL(fileURLWithPath: #filePath)
        while dir.path != "/" {
            dir.deleteLastPathComponent()
            let candidate = dir.appendingPathComponent("Resources")
            if FileManager.default.fileExists(atPath: candidate.appendingPathComponent("chapters").path) { return candidate }
        }
        return bundled ?? URL(fileURLWithPath: "Resources")
    }
}
