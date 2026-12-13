import SwiftUI
import RustCore

/// O Rascunho: um arquivo `main.rs` para experimentar livremente.
@MainActor
@Observable
final class Playground {
    @ObservationIgnored let progress: ProgressStore
    @ObservationIgnored weak var app: AppModel?
    @ObservationIgnored private var language: AppLanguage

    static func starter(_ language: AppLanguage) -> String {
        language == .pt ? """
        fn main() {
            let nome = "Ferris";
            let idade = 8;
            println!("Olá, {nome}! Você tem {idade} anos.");
        }

        """ : """
        fn main() {
            let name = "Ferris";
            let age = 8;
            println!("Hello, {name}! You are {age} years old.");
        }

        """
    }

    var code: String {
        didSet { if code != oldValue { progress.playground = code } }
    }
    private(set) var outcome: RunOutcome?
    private(set) var running = false
    /// O código da última execução, para as marcas do editor valerem só enquanto ele não muda.
    private var ranCode: String?
    @ObservationIgnored private var task: Task<Void, Never>?

    init(progress: ProgressStore, language: AppLanguage) {
        self.progress = progress
        self.language = language
        code = progress.playground ?? Self.starter(language)
    }

    /// Depois da troca de idioma: o código salvo no arquivo do outro idioma, ou o inicial dele.
    func reload(language: AppLanguage) {
        task?.cancel()
        self.language = language
        code = progress.playground ?? Self.starter(language)
        outcome = nil
        running = false
    }

    func run() {
        guard let runner = app?.runner else { return }
        task?.cancel()
        running = true
        let code = self.code
        ranCode = code
        task = Task {
            let result = await runner.run(code)
            guard !Task.isCancelled else { return }
            outcome = result
            running = false
        }
    }

    /// Troca o código do Rascunho (por um exemplo de capítulo, por exemplo) e abre a tela.
    func open(_ source: String) {
        code = source
        outcome = nil
        app?.route = .playground
    }

    func reset() {
        task?.cancel()
        code = Self.starter(language)
        outcome = nil
        running = false
    }

    var marks: [LineMark] {
        guard let outcome, ranCode == code else { return [] }
        var marks = outcome.diagnostics.compactMap { d in
            d.line(in: "main.rs").map { LineMark(line: $0, message: d.message, severity: d.level == .error ? .error : .warning) }
        }
        if let location = outcome.panic?.location, location.file == "main.rs" {
            marks.append(LineMark(line: location.line, message: outcome.panic?.message ?? "", severity: .error))
        }
        return marks
    }

    /// Exemplos curtos para começar, no painel.
    static func samples(_ language: AppLanguage) -> [(title: String, code: String)] {
        language == .pt ? portugueseSamples : englishSamples
    }

    static let englishSamples: [(title: String, code: String)] = [
        ("Hello, world", starter(.en)),
        ("A loop with a value", """
        fn main() {
            let mut n = 27u64;
            let mut steps = 0;
            let end = loop {
                if n == 1 {
                    break steps;
                }
                n = if n % 2 == 0 { n / 2 } else { 3 * n + 1 };
                steps += 1;
            };
            println!("Collatz of 27 reaches 1 in {end} steps");
        }

        """),
        ("Move and borrow", """
        fn size(s: &String) -> usize {
            s.len()
        }

        fn main() {
            let a = String::from("rustacean");
            let n = size(&a); // borrows: a is still valid
            let b = a;        // moves: a is no longer valid
            println!("{b} has {n} bytes");
            // println!("{a}"); // uncomment this line and read error E0382
        }

        """),
        ("A panic at run time", """
        fn main() {
            let v = vec![10, 20, 30];
            let i = v.len();
            println!("the last one is {}", v[i - 1]);
            println!("and after it comes {}", v[i]);
        }

        """),
    ]

    static let portugueseSamples: [(title: String, code: String)] = [
        ("Olá, mundo", starter(.pt)),
        ("Laço com valor", """
        fn main() {
            let mut n = 27u64;
            let mut passos = 0;
            let fim = loop {
                if n == 1 {
                    break passos;
                }
                n = if n % 2 == 0 { n / 2 } else { 3 * n + 1 };
                passos += 1;
            };
            println!("Collatz de 27 chega a 1 em {fim} passos");
        }

        """),
        ("Mover e emprestar", """
        fn tamanho(s: &String) -> usize {
            s.len()
        }

        fn main() {
            let a = String::from("ferrugem");
            let n = tamanho(&a); // empresta: a continua valendo
            let b = a;           // move: a deixa de valer
            println!("{b} tem {n} bytes");
            // println!("{a}"); // tire o comentário e leia o erro E0382
        }

        """),
        ("Pânico em tempo de execução", """
        fn main() {
            let v = vec![10, 20, 30];
            let i = v.len();
            println!("o último é {}", v[i - 1]);
            println!("e depois dele vem {}", v[i]);
        }

        """),
    ]
}

struct PlaygroundView: View {
    @Environment(AppModel.self) private var app
    @State private var revealLine: LineReveal?

    var body: some View {
        @Bindable var playground = app.playground
        VStack(spacing: 0) {
            header
            Divider().overlay(Theme.hairline)
            VSplitView {
                CodeEditor(text: $playground.code, marks: playground.marks, revealLine: revealLine) { playground.run() }
                    .frame(minHeight: 160, idealHeight: 420)
                    .background(Theme.panel)
                output
                    .frame(minHeight: 160, idealHeight: 280)
            }
        }
        .toolbar {
            ToolbarSpacer(.flexible, placement: .primaryAction)
            ToolbarItem(placement: .primaryAction) {
                Button { playground.run() } label: {
                    HStack(spacing: 6) {
                        Label(app.t("Run", "Executar"), systemImage: "play.fill").labelStyle(.titleAndIcon)
                        KeyHint(keys: "⌘↩")
                    }
                }
                .buttonStyle(.glassProminent)
                .tint(Theme.accent)
                .disabled(app.runner == nil)
                .accessibilityLabel(app.t("Run", "Executar"))
                .help(app.t("Compile and run main.rs (⌘↩)", "Compilar e rodar main.rs (⌘↩)"))
            }
        }
        .focusedSceneValue(\.playground, playground)
        .onChange(of: playground.outcome.map { $0.compiled }) { _, compiled in
            guard let compiled else { return }
            AccessibilityNotification.Announcement(compiled
                ? app.t("Program ran.", "Programa executado.")
                : app.t("Did not compile.", "Não compilou.")).post()
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                LabelText(app.t("main.rs · edition \(Toolchain.edition)", "main.rs · edição \(Toolchain.edition)"), color: Theme.link)
                Text(app.t("Playground", "Rascunho")).font(Theme.screenTitle).foregroundStyle(Theme.text)
            }
            Spacer(minLength: 12)
            if app.playground.running {
                Pill(text: app.t("Compiling", "Compilando"), symbol: "circle.dotted")
            } else if let outcome = app.playground.outcome {
                if !outcome.compiled {
                    Pill(text: app.t("Doesn't compile", "Não compila"), color: Theme.fail, symbol: "exclamationmark.triangle.fill")
                } else if outcome.panic != nil {
                    Pill(text: app.t("Panic", "Pânico"), color: Theme.fail, symbol: "exclamationmark.triangle.fill")
                } else if let status = outcome.process?.status, status != 0 {
                    Pill(text: app.t("Failed", "Falhou"), color: Theme.fail, symbol: "xmark")
                } else {
                    Pill(text: app.t("Ran", "Executado"), color: Theme.pass, symbol: "checkmark")
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    @ViewBuilder private var output: some View {
        if app.toolchainState == .missing {
            ToolchainMissing()
        } else if let outcome = app.playground.outcome {
            ScrollView {
                RunOutput(outcome: outcome, fileName: "main.rs") { revealLine = LineReveal(line: $0) }
                    .padding(14)
            }
            .opacity(app.playground.running ? 0.55 : 1)
        } else if app.playground.running {
            ProgressView(app.t("Compiling…", "Compilando…")).frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            EmptyState(symbol: "play.circle", title: app.t("Write and run", "Escreva e execute"),
                       text: app.t("Use Run (⌘↩). rustc compiles main.rs with edition \(Toolchain.edition) and the output shows up here.",
                                   "Use Executar (⌘↩). O rustc compila main.rs na edição \(Toolchain.edition) e a saída aparece aqui."))
        }
    }
}

struct PlaygroundInspector: View {
    @Environment(AppModel.self) private var app
    @State private var pending: String?

    private var samples: [(title: String, code: String)] {
        Playground.samples(app.language) + app.course.chapters.compactMap { chapter in
            chapter.sample.map { ("\(chapter.number). \(chapter.title)", $0) }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(app.t("Playground", "Rascunho")).font(Theme.panelTitle)
                    MarkdownText(text: app.t(
                        "Run a program with `fn main` or put `// rustc --test` on the first line to run tests. Your code is saved between launches.",
                        "Execute um programa com `fn main` ou escreva `// rustc --test` na primeira linha para rodar testes. O código fica salvo entre sessões."), size: 13.5)
                }
                VStack(alignment: .leading, spacing: 2) {
                    LabelText(app.t("Examples", "Exemplos")).padding(.bottom, 6)
                    ForEach(samples, id: \.title) { sample in
                        Button { load(sample.code) } label: {
                            HStack {
                                Image(systemName: "doc.text").foregroundStyle(Theme.secondary)
                                Text(sample.title).foregroundStyle(Theme.prose)
                                Spacer()
                            }
                            .padding(.vertical, 5)
                            .padding(.horizontal, 6)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    LabelText(app.t("How it runs", "Como roda"))
                    MarkdownText(text: app.t("""
                    - Compiled in debug mode: integer overflow and an index past the end of a vector become a `panic!`, as with `cargo run`.
                    - No `Cargo.toml`: only the standard library, no outside crates.
                    - No input: `stdin` is empty.
                    - The program is stopped after \(RustRunner.runTimeLimit.components.seconds) s.
                    """, """
                    - Compilado em modo de depuração: estouro de inteiro e índice fora do vetor viram `panic!`, como no `cargo run`.
                    - Sem `Cargo.toml`: só a biblioteca padrão, nada de crates de fora.
                    - Sem entrada: `stdin` chega vazio.
                    - O programa é interrompido depois de \(RustRunner.runTimeLimit.components.seconds) s.
                    """), size: 13)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollEdgeEffectStyle(.soft, for: .top)
        .confirmationDialog(app.t("Replace the Playground code?", "Trocar o código do Rascunho?"), isPresented: Binding(get: { pending != nil }, set: { if !$0 { pending = nil } })) {
            Button(app.t("Replace", "Trocar"), role: .destructive) {
                if let pending { app.playground.open(pending) }
                pending = nil
            }
        } message: {
            Text(app.t("What is in the editor is replaced by the example.", "O que está no editor dá lugar ao exemplo."))
        }
    }

    private func load(_ code: String) {
        let current = app.playground.code
        let isSample = samples.contains { $0.code == current }
        if isSample { app.playground.open(code) } else { pending = code }
    }
}
