import Foundation
import Testing
@testable import RustCore

@Suite(.serialized) struct Runner {
    var runner: RustRunner? { toolchain.map { RustRunner(toolchain: $0, language: .pt) } }

    @Test(.enabled(if: toolchain != nil)) func runsAProgram() async {
        let outcome = await runner!.run("fn main() { println!(\"olá, {}\", 40 + 2); }")
        #expect(outcome.compiled)
        #expect(outcome.process?.stdout == "olá, 42\n")
        #expect(outcome.process?.status == 0)
    }

    @Test(.enabled(if: toolchain != nil)) func runsTestHarnessInPlayground() async {
        let passing = await runner!.run("""
        // rustc --test
        #[test]
        fn soma() {
            assert_eq!(2 + 2, 4);
        }
        """)
        #expect(passing.compiled)
        #expect(passing.process?.status == 0)
        #expect(passing.process?.stdout.contains("test soma ... ok") == true)

        let failing = await runner!.run("""
        // rustc --test
        #[test]
        fn falha() {
            assert_eq!(2 + 2, 5);
        }
        """)
        #expect(failing.compiled)
        #expect(failing.process?.status != 0)
        #expect(failing.process?.stdout.contains("test falha ... FAILED") == true)
    }

    @Test(.enabled(if: toolchain != nil)) func reportsCompileErrors() async throws {
        let outcome = await runner!.run("""
        fn main() {
            let s = String::from("oi");
            let t = s;
            println!("{s} {t}");
        }
        """)
        #expect(!outcome.compiled)
        let error = try #require(outcome.errors.first)
        #expect(error.code == "E0382")
        #expect(error.line(in: "main.rs") == 4)
        #expect(error.rendered.contains("value borrowed here after move"))
        #expect(error.explanation?.isEmpty == false)
        #expect(ErrorGlossary.entry(error.code, in: .pt) != nil)
    }

    @Test(.enabled(if: toolchain != nil)) func hidesTheRustcBuildPath() async throws {
        let outcome = await runner!.run("fn main() { let s = fromat!(\"oi\"); }")
        let error = try #require(outcome.errors.first)
        #expect(error.rendered.contains("library/alloc/src/macros.rs"))
        #expect(!error.rendered.contains("/rustc/"))
    }

    @Test(.enabled(if: toolchain != nil)) func reportsPanics() async throws {
        let outcome = await runner!.run("""
        fn main() {
            let v = vec![1, 2, 3];
            let i = v.len();
            println!("{}", v[i]);
        }
        """)
        let panic = try #require(outcome.panic)
        #expect(panic.location?.line == 4)
        #expect(panic.message.contains("index out of bounds"))
        #expect(outcome.process?.status != 0)
    }

    @Test(.enabled(if: toolchain != nil)) func stopsEndlessPrograms() async {
        let outcome = await runner!.run("fn main() { loop { print!(\"x\"); } }")
        #expect(outcome.process?.timedOut == true || outcome.process?.truncated == true)
    }

    @Test(.enabled(if: toolchain != nil)) func stopsEndlessTests() async throws {
        let exercise = try #require(course.exercise(id: "variaveis1"))
        let clock = ContinuousClock()
        let start = clock.now
        let outcome = await runner!.test(exercise, code: """
        fn contar_ate(n: u32) -> u32 {
            let mut c = 0;
            while c != n + 1 { c += 0; }
            c
        }
        """)
        guard case .ran(let results, _) = outcome else {
            Issue.record("não rodou: \(outcome)")
            return
        }
        #expect(results.allSatisfy { $0.outcome == .timedOut })
        #expect(clock.now - start < .seconds(20))
    }

    @Test(.enabled(if: toolchain != nil)) func readsAssertions() async throws {
        let exercise = try #require(course.exercise(id: "variaveis1"))
        let outcome = await runner!.test(exercise, code: """
        fn contar_ate(n: u32) -> u32 {
            println!("contando até {n}");
            n + 1
        }
        """)
        guard case .ran(let results, _) = outcome else {
            Issue.record("não rodou: \(outcome)")
            return
        }
        let first = try #require(results.first)
        #expect(first.outcome == .failed)
        #expect(first.left == "4")
        #expect(first.right == "3")
        #expect(first.output == "contando até 3")
        #expect(first.location?.file == "testes.rs")
        #expect(first.message?.hasPrefix("assertion") == true)
    }

    /// No inglês o módulo de testes é `tests`, e o arquivo do aluno tem nome próprio.
    @Test(.enabled(if: toolchain != nil)) func readsAssertionsInEnglish() async throws {
        let exercise = try #require(courses[.en]!.exercise(id: "variaveis1"))
        #expect(exercise.fileName == "counter.rs")
        let outcome = await RustRunner(toolchain: toolchain!, language: .en).test(exercise, code: """
        fn count_to(n: u32) -> u32 {
            println!("counting to {n}");
            n + 1
        }
        """)
        guard case .ran(let results, _) = outcome else {
            Issue.record("não rodou: \(outcome)")
            return
        }
        let first = try #require(results.first)
        #expect(first.outcome == .failed)
        #expect(first.left == "4")
        #expect(first.right == "3")
        #expect(first.output == "counting to 3")
        #expect(first.location?.file == "tests.rs")
        #expect(first.test.title == "Counting to 3 gives 3")
    }
}

@Suite struct ProcessOutput {
    /// A última linha que o processo escreve antes de sair é a que diz `... ok`: se ela se perde
    /// na leitura do pipe, um teste que passou aparece como falha.
    @Test func keepsTheLastLine() async throws {
        let sh = URL(fileURLWithPath: "/bin/sh")
        try await withThrowingTaskGroup(of: String.self) { group in
            for i in 0..<300 {
                group.addTask {
                    let result = try await ProcessRunner.run(sh, arguments: ["-c", "echo inicio; echo fim \(i)"])
                    return result.stdout == "inicio\nfim \(i)\n" ? "" : result.stdout
                }
            }
            for try await lost in group {
                #expect(lost.isEmpty, "saída incompleta: \(lost.debugDescription)")
            }
        }
    }

    /// Um neto que segura o pipe não prende a rodada além do limite.
    @Test func doesNotWaitForGrandchildren() async throws {
        let result = try await ProcessRunner.run(URL(fileURLWithPath: "/bin/sh"), arguments: ["-c", "sleep 30 & echo pronto"])
        #expect(result.stdout == "pronto\n")
        #expect(result.duration < .seconds(5))
    }
}

@Suite struct Examples {
    @Test func wrapsLooseCodeInMain() {
        let example = CodeExample(info: "rust", body: "# let x = 1;\nprintln!(\"{x}\");")
        #expect(example.display == "println!(\"{x}\");")
        #expect(example.source == "fn main() {\nlet x = 1;\nprintln!(\"{x}\");\n}\n")
        #expect(example.mode == .run)
    }

    @Test func keepsAttributesVisible() {
        let example = CodeExample(info: "rust,compile_fail", body: "#[derive(Debug)]\nstruct P;\nfn main() {}")
        #expect(example.display.hasPrefix("#[derive(Debug)]"))
        #expect(example.mode == .compileFail)
    }

    @Test func textIsNotRun() {
        #expect(CodeExample(info: "text", body: "$ cargo run").mode == .display)
        #expect(CodeExample(info: "rust,ignore", body: "x").mode == .display)
    }

    @Test func keepsTestHarnessWithoutMain() {
        let example = CodeExample(info: "rust,playground", body: "// rustc --test\n#[test]\nfn ok() { assert!(true); }")
        #expect(CodeExample.usesTestHarness(example.source))
        #expect(!example.source.contains("fn main()"))
        #expect(example.mode == .run)
    }
}

@Suite struct Highlighting {
    func kinds(_ code: String) -> [String: HighlightKind] {
        let ns = code as NSString
        return Dictionary(Highlighter.rust(code).map { (ns.substring(with: $0.range), $0.kind) }, uniquingKeysWith: { a, _ in a })
    }

    @Test func basics() {
        let k = kinds("fn soma<'a>(x: &'a str) -> i32 { println!(\"oi\"); let c = 'x'; 42 } // fim")
        #expect(k["fn"] == .keyword)
        #expect(k["'a"] == .lifetime)
        #expect(k["str"] == .type)
        #expect(k["println!"] == .macro)
        #expect(k["\"oi\""] == .string)
        #expect(k["'x'"] == .string)
        #expect(k["42"] == .number)
        #expect(k["// fim"] == .comment)
    }

    @Test func rawStringsAndAttributes() {
        let k = kinds("#[derive(Debug)]\nlet s = r#\"a \"b\"\"#;")
        #expect(k["#[derive(Debug)]"] == .attribute)
        #expect(k["r#\"a \"b\"\"#"] == .string)
    }
}
