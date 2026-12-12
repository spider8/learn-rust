import Foundation
import Testing
@testable import RustCore

/// Precisa do Rust instalado: sem ele os testes que compilam são pulados. O mesmo caminho do
/// app, mas síncrono, porque uma global não pode esperar.
let toolchain: Toolchain? = Toolchain.candidates().lazy.compactMap { url -> Toolchain? in
    guard FileManager.default.isExecutableFile(atPath: url.path) else { return nil }
    let process = Process()
    let pipe = Pipe()
    process.executableURL = url
    process.arguments = ["--version"]
    process.environment = Toolchain.environment(for: url)
    process.standardOutput = pipe
    process.standardError = FileHandle.nullDevice
    guard (try? process.run()) != nil else { return nil }
    let version = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
    process.waitUntilExit()
    guard process.terminationStatus == 0, version.hasPrefix("rustc ") else { return nil }
    return Toolchain(rustc: url, version: version.trimmingCharacters(in: .whitespacesAndNewlines))
}.first
let course = try! Course.load(from: Course.resourceDirectory)
/// Os exercícios com arquivo para escrever e testes para passar; os de previsão ficam de fora.
let graded = course.exercises.filter { $0.kind != .predict }
let predictions = course.exercises.filter { $0.kind == .predict }

@Suite struct CourseLoading {
    @Test func everyExerciseHasTests() throws {
        #expect(!course.exercises.isEmpty)
        for exercise in graded {
            #expect(!exercise.testCases.isEmpty, "\(exercise.id) sem testes")
            #expect(!exercise.hints.isEmpty, "\(exercise.id) sem dicas")
        }
        for exercise in predictions {
            let prediction = try #require(exercise.prediction)
            #expect(prediction.options.count >= 3, "\(exercise.id): poucas opções")
            #expect(Set(prediction.options.map(\.id)).count == prediction.options.count)
            let expect = prediction.expect
            #expect([expect.error != nil, expect.output != nil, expect.panics == true].filter { $0 }.count == 1,
                    "\(exercise.id): a expectativa diz uma coisa só")
        }
    }

    @Test func forbiddenWordsIgnoreCommentsAndStrings() throws {
        let exercise = try #require(course.exercises.first { !$0.forbidden.isEmpty })
        let word = exercise.forbidden[0].word
        #expect(exercise.violations(in: "// \(word)\nlet s = \"\(word)\";\nlet x = 1;").isEmpty)
        #expect(exercise.violations(in: "let a = \(word)ar();\nlet b = x.\(word)();").map(\.line) == [2])
    }

    @Test func exerciseIdsAreUnique() {
        let ids = course.exercises.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test func testNamesComeFromDocComments() {
        let cases = TestCase.parse("""
        use super::*;

        /// Soma dois números
        #[test]
        fn soma() {}

        #[test]
        #[should_panic]
        fn sem_titulo() {}
        """)
        #expect(cases == [TestCase(function: "soma", title: "Soma dois números"),
                          TestCase(function: "sem_titulo", title: "sem titulo")])
    }
}

@Suite(.serialized) struct Grading {
    /// A solução de referência passa em todos os testes, pelo mesmo caminho que o app usa.
    @Test(.enabled(if: toolchain != nil), arguments: graded)
    func solutionPasses(_ exercise: Exercise) async {
        let runner = RustRunner(toolchain: toolchain!)
        let outcome = await runner.test(exercise, code: exercise.solution)
        guard case .ran(let results, _) = outcome else {
            Issue.record("\(exercise.id): a solução não rodou: \(outcome)")
            return
        }
        for result in results where !result.passed {
            Issue.record("\(exercise.id) · \(result.test.title): \(result.message ?? "") \(result.left ?? "") \(result.right ?? "")")
        }
    }

    /// O código inicial não passa em tudo: o exercício tem o que fazer.
    @Test(.enabled(if: toolchain != nil), arguments: graded)
    func starterFails(_ exercise: Exercise) async {
        let runner = RustRunner(toolchain: toolchain!)
        let outcome = await runner.test(exercise, code: exercise.starter)
        switch outcome {
        case .compileFailed(let errors):
            #expect(exercise.kind == .fix, "\(exercise.id): o código inicial de um exercício de escrever deve compilar")
            // O código citado no conceito é o primeiro erro, e uma dica que diz "O E0xxx diz…" fala
            // de um erro que o código inicial dá (outras dicas podem citar o erro de um conserto errado).
            let codes = errors.compactMap(\.code)
            if let cited = errorCode(in: exercise.concept) {
                #expect(codes.first == cited, "\(exercise.id): o conceito cita \(cited), o rustc deu \(codes)")
            }
            for hint in exercise.hints {
                if let match = hint.firstMatch(of: /O (E0\d{3}) diz/) {
                    let cited = String(match.1)
                    #expect(codes.contains(cited), "\(exercise.id): uma dica cita \(cited), o rustc deu \(codes)")
                }
            }
        case .ran(let results, _):
            #expect(results.contains { !$0.passed }, "\(exercise.id): o código inicial já passa em tudo")
        case .rejected:
            #expect(exercise.kind == .refactor, "\(exercise.id): só um exercício de refatorar começa com palavra proibida")
        case .failed(let message):
            Issue.record("\(exercise.id): \(message)")
        }
    }

    /// Respostas erradas mas plausíveis, em `WrongAnswers/<exercício>/`, não podem passar.
    @Test(.enabled(if: toolchain != nil)) func wrongAnswersAreRejected() async throws {
        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("WrongAnswers")
        let runner = RustRunner(toolchain: toolchain!)
        var checked = 0
        for id in try FileManager.default.contentsOfDirectory(atPath: folder.path) {
            guard let exercise = course.exercise(id: id) else { continue }
            let dir = folder.appendingPathComponent(id)
            for file in try FileManager.default.contentsOfDirectory(atPath: dir.path) where file.hasSuffix(".rs") {
                let code = try String(contentsOf: dir.appendingPathComponent(file), encoding: .utf8)
                let outcome = await runner.test(exercise, code: code)
                if case .ran(let results, _) = outcome, results.allSatisfy(\.passed) {
                    Issue.record("\(id)/\(file) passou em todos os testes")
                }
                checked += 1
            }
        }
        #expect(checked > 0)
    }
}

/// A resposta certa de cada previsão é o que o rustc faz de verdade com o programa.
@Suite(.serialized) struct Predictions {
    @Test(.enabled(if: toolchain != nil), arguments: predictions)
    func answerMatchesTheCompiler(_ exercise: Exercise) async throws {
        let expect = try #require(exercise.prediction?.expect)
        let outcome = await RustRunner(toolchain: toolchain!).run(exercise.starter, fileName: exercise.fileName)
        if let code = expect.error {
            #expect(outcome.errors.first?.code == code,
                    "\(exercise.id): esperava \(code), veio \(outcome.errors.map { $0.code ?? $0.message })")
        } else {
            let process = try #require(outcome.process, "\(exercise.id) não compilou: \(outcome.errors.map(\.message))")
            if expect.panics == true {
                #expect(outcome.panic != nil, "\(exercise.id) devia entrar em pânico")
            } else {
                #expect(process.stdout == expect.output, "\(exercise.id) imprimiu \(process.stdout.debugDescription)")
                #expect(process.status == 0)
            }
        }
    }
}

/// O primeiro código de erro (`E0277`) que um texto cita.
func errorCode(in text: String) -> String? {
    text.firstMatch(of: /E0\d{3}/).map { String($0.output) }
}

/// O leitor de capítulos só entende títulos `## `: um `###` ou `#` apareceria como texto.
@Test func headingsAreSecondLevel() {
    for chapter in course.chapters {
        var inCode = false
        for line in chapter.text.split(separator: "\n", omittingEmptySubsequences: false) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("```") { inCode.toggle(); continue }
            if !inCode, trimmed.hasPrefix("#") {
                #expect(trimmed.hasPrefix("## "), "\(chapter.id): \(trimmed)")
            }
        }
    }
}

/// Todo diagrama de memória dos capítulos se lê sem erro.
@Test func everyMemoryDiagramParses() throws {
    var parsed = 0
    for chapter in course.chapters {
        for example in CodeExample.all(in: chapter.text) where example.language == "memoria" {
            #expect(throws: Never.self, "\(chapter.id)") { try MemoryDiagram(example.display) }
            // Até aqui o bloco cabe ao lado da pilha na janela padrão; passou disso, o leitor
            // precisa rolar o desenho de lado.
            for step in (try? MemoryDiagram(example.display))?.steps ?? [] {
                for block in step.heap {
                    #expect(block.cells.count <= 18, "\(chapter.id): o bloco \(block.id) tem \(block.cells.count) células")
                }
            }
            parsed += 1
        }
    }
    #expect(parsed > 0)
}

/// Todo exemplo dos capítulos faz o que o texto promete: compila e roda sem erro, entra em
/// pânico quando é `should_panic`, e não compila quando é `compile_fail`.
@Suite(.serialized) struct ChapterExamples {
    static let examples: [(chapter: String, index: Int, example: CodeExample)] = course.chapters.flatMap { chapter in
        CodeExample.all(in: chapter.text).enumerated().map { (chapter.id, $0.offset + 1, $0.element) }
    }

    @Test(.enabled(if: toolchain != nil)) func everyExampleBehaves() async {
        let runner = RustRunner(toolchain: toolchain!)
        var ran = 0
        for (chapter, index, example) in Self.examples where example.runnable {
            let outcome = await runner.run(example.source)
            let name = "\(chapter), exemplo \(index)"
            switch example.mode {
            case .compileFail:
                #expect(!outcome.compiled, "\(name) devia não compilar")
                if let code = example.expectedError {
                    #expect(outcome.errors.first?.code == code,
                            "\(name): esperava \(code), veio \(outcome.errors.map { $0.code ?? $0.message })")
                }
            case .run:
                guard let process = outcome.process else {
                    Issue.record("\(name) não compilou: \(outcome.errors.map(\.rendered).joined(separator: "\n"))")
                    continue
                }
                if example.panics {
                    #expect(outcome.panic != nil, "\(name) devia entrar em pânico")
                } else {
                    #expect(process.status == 0 && !process.timedOut, "\(name) terminou com \(process.status): \(process.stderr)")
                }
                #expect(outcome.warnings.isEmpty != example.warns, "\(name): avisos \(outcome.warnings.map(\.message))")
            case .display:
                break
            }
            ran += 1
        }
        #expect(ran > 0)
    }
}
