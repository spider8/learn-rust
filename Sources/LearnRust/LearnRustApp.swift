import SwiftUI
import RustCore

@main
struct LearnRustApp: App {
    @State private var app = AppModel()
    @AppStorage("textScale") private var textScale = 1.0
    @AppStorage("showInspector") private var showInspector = true

    init() {
        // `-appearance light`, `dark`, `light-hc` ou `dark-hc` na linha de comando, para conferir
        // as telas em cada aparência sem mexer nos Ajustes do Sistema. Sem ele, segue o sistema.
        let names: [String: NSAppearance.Name] = [
            "light": .aqua, "dark": .darkAqua,
            "light-hc": .accessibilityHighContrastAqua, "dark-hc": .accessibilityHighContrastDarkAqua,
        ]
        if let key = UserDefaults.standard.string(forKey: "appearance"), let name = names[key] {
            NSApplication.shared.appearance = NSAppearance(named: name)
        }
        // `-window 1160x680` abre a janela num tamanho, para conferir o mínimo sem arrastar a borda.
        let size = (UserDefaults.standard.string(forKey: "window") ?? "").split(separator: "x").compactMap { Double($0) }
        if size.count == 2 { LaunchWindow.open(at: NSSize(width: size[0], height: size[1])) }
    }

    var body: some Scene {
        // Com id fixo, a janela salva continua reconhecível depois de uma atualização. Sem ele o
        // identificador sai do tipo da view, muda a cada modificador novo, e o macOS "restaura"
        // uma janela que não existe: o app abre sem janela nenhuma.
        WindowGroup("Learn Rust", id: "main") {
            ContentView()
                .environment(app)
                .environment(\.textScale, textScale)
                .environment(\.appLanguage, app.language)
                .environment(\.locale, app.language.locale)
                // Só a altura: a largura mínima sai das três colunas. Um mínimo declarado menor que
                // o do conteúdo faz a janela inteira ser centralizada e cortada dos dois lados.
                .frame(minHeight: 680)
        }
        .defaultSize(width: 1440, height: 900)
        .windowToolbarStyle(.unified(showsTitle: false))
        .commands {
            SidebarCommands()
            CommandGroup(after: .appInfo) {
                Button(app.t("Reset Progress…", "Zerar o progresso…")) { app.confirmingReset = true }
            }
            ExerciseCommands(language: app.language)
            // O menu Idioma: cada idioma escrito nele mesmo, o atual marcado, e a troca na hora.
            CommandMenu(app.t("Language", "Idioma")) {
                Picker(app.t("Language", "Idioma"), selection: Binding(get: { app.language }, set: { app.setLanguage($0) })) {
                    ForEach(AppLanguage.allCases) { language in
                        Text(language.displayName).tag(language)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }
            CommandGroup(after: .sidebar) {
                Button(showInspector ? app.t("Hide Inspector", "Esconder o painel") : app.t("Show Inspector", "Mostrar o painel")) {
                    showInspector.toggle()
                }
                .keyboardShortcut("0", modifiers: [.command, .option])
                Divider()
                Button(app.t("Larger Text", "Aumentar o texto")) { textScale = TextScale.step(textScale, by: 1) }
                    .keyboardShortcut("+", modifiers: .command)
                    .disabled(textScale >= TextScale.steps.last!)
                Button(app.t("Smaller Text", "Diminuir o texto")) { textScale = TextScale.step(textScale, by: -1) }
                    .keyboardShortcut("-", modifiers: .command)
                    .disabled(textScale <= TextScale.steps.first!)
                Button(app.t("Actual Text Size", "Tamanho original do texto")) { textScale = 1 }
                    .keyboardShortcut("0", modifiers: .command)
                    .disabled(textScale == 1)
            }
            CommandGroup(replacing: .help) {
                Button(app.t("Welcome", "Boas-vindas")) { app.route = .welcome }
                Button(app.t("First Chapter: ", "Primeiro capítulo: ") + (app.course.chapters.first?.title ?? "")) {
                    if let first = app.course.chapters.first { app.route = .chapter(first.id) }
                }
                Button(app.t("Playground", "Rascunho")) { app.route = .playground }
                Divider()
                Link("The Rust Programming Language", destination: URL(string: "https://doc.rust-lang.org/book/")!)
                Link(app.t("Standard Library Documentation", "Documentação da biblioteca padrão"),
                     destination: URL(string: "https://doc.rust-lang.org/std/")!)
                Link(app.t("Compiler Error Index", "Índice de erros do compilador"),
                     destination: URL(string: "https://doc.rust-lang.org/error_codes/error-index.html")!)
            }
        }
    }
}

/// O tamanho pedido por `-window`, aplicado à primeira janela que aparecer.
@MainActor
private enum LaunchWindow {
    private static var pending: NSSize?

    static func open(at size: NSSize) {
        pending = size
        // Na primeira atualização da janela, e não quando ela vira a principal: aberto em segundo
        // plano (`open -g`), o app nunca recebe esse aviso.
        NotificationCenter.default.addObserver(forName: NSWindow.didUpdateNotification, object: nil, queue: .main) { note in
            guard let window = note.object as? NSWindow else { return }
            Task { @MainActor in
                guard let size = pending, window.canBecomeMain else { return }
                pending = nil
                let least = window.contentMinSize
                window.setContentSize(NSSize(width: max(size.width, least.width), height: max(size.height, least.height)))
            }
        }
    }
}

struct ContentView: View {
    @Environment(AppModel.self) private var app
    @AppStorage("showInspector") private var showInspector = true

    var body: some View {
        NavigationSplitView {
            Sidebar()
        } detail: {
            detail
                .frame(minWidth: 560, maxWidth: .infinity, maxHeight: .infinity)
        }
        // Aplicado ao split view, e não ao detalhe, o painel vira uma coluna de altura total em
        // vidro, com a sua parte da barra de ferramentas por cima.
        .inspector(isPresented: $showInspector) {
            inspector
                .inspectorColumnWidth(min: 280, ideal: 330, max: 440)
                .background { BehindWindowMaterial().ignoresSafeArea() }
                .toolbar {
                    ToolbarSpacer(.flexible)
                    ToolbarItem(placement: .primaryAction) { inspectorToggle }
                }
        }
        .toolbar {
            ToolbarItem(placement: .navigation) { breadcrumb }
                .sharedBackgroundVisibility(.hidden)
        }
        // Sem `.toolbarBackgroundVisibility(.hidden)`: ele também desliga o efeito de borda da
        // rolagem, e o texto passava por baixo do caminho na barra.
        .confirmationDialog(app.t("Reset progress?", "Zerar o progresso?"), isPresented: Bindable(app).confirmingReset) {
            Button(app.t("Reset", "Zerar"), role: .destructive) { app.resetProgress() }
        } message: {
            Text(app.t(
                "Deletes the code you wrote in the exercises, the passed tests, the hints you saw, the chapters you read and the Playground, in English. Your Portuguese progress stays. This cannot be undone.",
                "Apaga o código que você escreveu nos exercícios, os testes passados, as dicas vistas, os capítulos lidos e o Rascunho, em português. O progresso em inglês fica. Não dá para desfazer."))
        }
    }

    @ViewBuilder private var detail: some View {
        switch app.route {
        case .welcome: WelcomeView()
        case .playground: PlaygroundView()
        case .chapter:
            if let chapter = app.currentChapter { ChapterView(chapter: chapter).id(chapter.id + app.language.rawValue) }
        case .exercise:
            if let exercise = app.currentExercise {
                ExerciseView(session: app.session(exercise)).id(exercise.id + app.language.rawValue)
            }
        }
    }

    @ViewBuilder private var inspector: some View {
        switch app.route {
        case .welcome: WelcomeInspector()
        case .playground: PlaygroundInspector()
        case .chapter:
            if let chapter = app.currentChapter { ChapterInspector(chapter: chapter).id(chapter.id + app.language.rawValue) }
        case .exercise:
            if let exercise = app.currentExercise {
                ExerciseInspector(session: app.session(exercise)).id(exercise.id + app.language.rawValue)
            }
        }
    }

    private var breadcrumb: some View {
        let (section, title): (String, String) = switch app.route {
        case .welcome: ("Learn Rust", app.t("Welcome", "Boas-vindas"))
        case .playground: (app.t("Lab", "Laboratório"), app.t("Playground", "Rascunho"))
        case .chapter: (app.t("Chapter ", "Capítulo ") + "\(app.currentChapter?.number ?? 0)", app.currentChapter?.title ?? "")
        // Só o número: com o nome do capítulo, numa janela estreita o caminho empurrava o
        // Testar para o menu de sobra da barra.
        case .exercise: (app.currentChapter.map { app.t("Chapter ", "Capítulo ") + "\($0.number)" } ?? app.t("Exercises", "Exercícios"),
                         app.currentExercise?.title ?? "")
        }
        return HStack(spacing: 6) {
            Text(section).foregroundStyle(Theme.secondary)
            Image(systemName: "chevron.compact.right").foregroundStyle(Theme.tertiary)
            Text(title).fontWeight(.semibold)
        }
        .font(.body)
        .lineLimit(1)
        .padding(.horizontal, 6)
    }

    private var inspectorToggle: some View {
        Button { showInspector.toggle() } label: {
            Label(showInspector ? app.t("Hide Inspector", "Esconder o painel") : app.t("Show Inspector", "Mostrar o painel"),
                  systemImage: "sidebar.right")
        }
        .labelStyle(.iconOnly)
        .help(showInspector ? app.t("Hide Inspector (⌥⌘0)", "Esconder o painel (⌥⌘0)") : app.t("Show Inspector (⌥⌘0)", "Mostrar o painel (⌥⌘0)"))
    }
}

struct Sidebar: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        // O rodapé fica abaixo da lista, e não num safeAreaInset: numa janela baixa a última
        // linha da lista aparecia por baixo dele.
        VStack(spacing: 0) {
            list
                .safeAreaBar(edge: .top, spacing: 4) { ToolchainHeader() }
                .scrollEdgeEffectStyle(.hard, for: .top)
            Divider().padding(.horizontal, 12)
            ProgressFooter()
        }
        // Na raiz da coluna: aplicada só à lista, de dentro da pilha, a largura era ignorada e
        // numa primeira abertura a barra lateral saía estreita, com os nomes cortados.
        .navigationSplitViewColumnWidth(min: 230, ideal: 270, max: 340)
    }

    private var list: some View {
        List(selection: Binding(get: { app.route }, set: { if let r = $0 { app.route = r } })) {
            NavigationLink(value: Route.welcome) {
                SidebarLabel(title: app.t("Welcome", "Boas-vindas"), symbol: "house")
            }
            NavigationLink(value: Route.playground) {
                SidebarLabel(title: app.t("Playground", "Rascunho"), symbol: "square.and.pencil")
            }
            ForEach(app.course.chapters) { chapter in
                Section("\(chapter.number). \(chapter.title)") {
                    NavigationLink(value: Route.chapter(chapter.id)) {
                        Label {
                            HStack(spacing: 6) {
                                Text(app.t("Reading", "Leitura")).lineLimit(1)
                                Spacer(minLength: 4)
                                if app.progress.isRead(chapter.id) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .rowTint(Theme.pass)
                                        .accessibilityLabel(app.t("read", "lido"))
                                }
                            }
                        } icon: {
                            Image(systemName: "book").whiteWhenSelected()
                        }
                        .whiteWhenSelected()
                    }
                    ForEach(chapter.exercises) { exercise in
                        NavigationLink(value: Route.exercise(exercise.id)) {
                            ExerciseRow(exercise: exercise, progress: app.progress.progress(exercise.id))
                        }
                    }
                }
            }
        }
        .listStyle(.sidebar)
    }
}

private struct ExerciseRow: View {
    @Environment(\.appLanguage) private var lang
    let exercise: Exercise
    let progress: ExerciseProgress

    var body: some View {
        Label {
            HStack(spacing: 6) {
                Text(exercise.title).lineLimit(1)
                Spacer(minLength: 4)
                if progress.solved {
                    Image(systemName: "checkmark.circle.fill")
                        .rowTint(Theme.pass)
                        .accessibilityLabel(lang.t("solved", "resolvido"))
                } else if progress.total > 0 {
                    Text("\(progress.passed)/\(progress.total)")
                        .font(.subheadline.monospacedDigit())
                        .rowTint(Theme.secondary)
                }
            }
        } icon: {
            Image(systemName: exercise.kind.symbol)
                .rowTint(progress.solved ? Theme.pass : Theme.secondary)
        }
        .whiteWhenSelected()
        .help("\(exercise.kind.label(lang)): \(exercise.concept)")
    }
}

private struct SidebarLabel: View {
    let title: String
    let symbol: String

    var body: some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: symbol).whiteWhenSelected()
        }
        .whiteWhenSelected()
    }
}

/// Cor de um ícone ou selo numa linha da barra lateral. Na linha selecionada vira branco:
/// sobre o azul da seleção as cores do app somem, ainda mais com "Aumentar contraste".
private struct RowTint: ViewModifier {
    @Environment(\.backgroundProminence) private var prominence
    let color: Color

    func body(content: Content) -> some View {
        content.foregroundStyle(prominence == .increased ? AnyShapeStyle(.white) : AnyShapeStyle(color))
    }
}

/// Branco na linha selecionada, e a cor do sistema fora dela. O sistema já faz isso, menos no
/// escuro com "Aumentar contraste", em que deixa texto e ícone num azul-claro apagado sobre
/// o azul da seleção. O ícone de um `Label` não herda o estilo do rótulo: leva o seu.
private struct WhiteWhenSelected: ViewModifier {
    @Environment(\.backgroundProminence) private var prominence

    func body(content: Content) -> some View {
        if prominence == .increased {
            content.foregroundStyle(.white)
        } else {
            content
        }
    }
}

private extension View {
    func rowTint(_ color: Color) -> some View { modifier(RowTint(color: color)) }
    func whiteWhenSelected() -> some View { modifier(WhiteWhenSelected()) }
}

/// Quantos exercícios já passaram em todos os testes.
private struct ProgressFooter: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        let total = app.course.exercises.count
        let solved = app.solvedCount
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text(app.t("Progress", "Progresso"))
                Spacer()
                Text(app.t("\(solved) of \(total) exercises", "\(solved) de \(total) exercícios")).monospacedDigit()
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Theme.secondary)
            ProgressView(value: Double(solved), total: Double(max(total, 1)))
                .accessibilityLabel(app.t("Progress", "Progresso"))
                .accessibilityValue(app.t("\(solved) of \(total) exercises", "\(solved) de \(total) exercícios"))
                .tint(Theme.pass)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
    }
}

/// O compilador em uso, no topo da barra lateral.
private struct ToolchainHeader: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        HStack(spacing: 10) {
            Text("&")
                .font(.system(size: 17, weight: .heavy, design: .monospaced))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(Theme.brand.gradient, in: RoundedRectangle(cornerRadius: Theme.rowRadius, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text("learn-rust").font(.body.weight(.semibold).monospaced())
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(app.toolchainState == .missing ? Theme.warn : Theme.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .help(app.toolchainState.toolchain?.version ?? subtitle)
        .accessibilityElement(children: .combine)
        .padding(.horizontal, 18)
        .padding(.vertical, 6)
    }

    private var subtitle: String {
        switch app.toolchainState {
        case .searching: app.t("Looking for rustc…", "Procurando o rustc…")
        case .found(let toolchain): "rustc \(toolchain.shortVersion) · " + app.t("edition", "edição") + " \(Toolchain.edition)"
        case .missing: app.t("Rust not found", "Rust não encontrado")
        }
    }
}
