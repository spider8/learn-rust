import AppKit
import SwiftUI
import RustCore

/// Um exercício: o editor em cima e, embaixo, os testes ou os erros do compilador. O enunciado
/// e as dicas ficam no painel da direita.
struct ExerciseView: View {
    @Environment(AppModel.self) private var app
    @Bindable var session: ExerciseSession
    @State private var revealLine: LineReveal?

    var body: some View {
        VStack(spacing: 0) {
            ExerciseHeader(session: session)
            Divider().overlay(Theme.hairline)
            VSplitView {
                CodeEditor(text: $session.code, marks: session.marks, revealLine: revealLine) { session.runTests() }
                    .frame(minHeight: 160, idealHeight: 380)
                    .background(Theme.panel)
                Group {
                    if app.toolchainState == .missing {
                        ToolchainMissing()
                    } else {
                        TestPanel(session: session) { revealLine = LineReveal(line: $0) }
                    }
                }
                .frame(minHeight: 220, idealHeight: 320)
            }
        }
        .toolbar { actions }
        .focusedSceneValue(\.exercise, session)
        .onChange(of: session.resultText) { _, text in
            if let text { AccessibilityNotification.Announcement(text).post() }
        }
        .confirmationDialog("Ver a solução antes de terminar?", isPresented: $session.confirmingSolution) {
            Button("Ver a solução") { session.openSolution() }
            Button("Continuar tentando", role: .cancel) {}
        } message: {
            Text("Ela continua aqui depois. Uma dica, ou a mensagem do compilador lida com calma, costuma bastar.")
        }
        .confirmationDialog("Restaurar o código inicial?", isPresented: $session.confirmingReset) {
            Button("Restaurar", role: .destructive) { session.resetToStarter() }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("O seu código dá lugar ao do começo do exercício.")
        }
        .sheet(isPresented: $session.showingSolution) {
            SolutionSheet(session: session)
        }
    }

    // Os atalhos ficam no menu Exercício (ExerciseCommands), que chama as mesmas ações.
    @ToolbarContentBuilder
    private var actions: some ToolbarContent {
        ToolbarSpacer(.flexible, placement: .primaryAction)
        ToolbarItemGroup(placement: .primaryAction) {
            Button { session.showPrevious() } label: {
                Label("Exercício anterior", systemImage: "chevron.left")
            }
            .disabled(session.previousExercise == nil)
            .help(session.previousExercise.map { "Exercício anterior: \($0.title) (⌘[)" } ?? "Este é o primeiro exercício")
            Button { session.showNext() } label: {
                Label("Próximo exercício", systemImage: "chevron.right")
            }
            .disabled(session.nextExercise == nil)
            .help(session.nextExercise.map { "Próximo exercício: \($0.title) (⌘])" } ?? "Este é o último exercício")
        }
        ToolbarSpacer(.fixed, placement: .primaryAction)
        ToolbarItemGroup(placement: .primaryAction) {
            Button { session.requestReset() } label: {
                Label("Restaurar o código inicial", systemImage: "arrow.counterclockwise")
            }
            .disabled(!session.canReset)
            .help("Restaurar o código inicial")
            Button { session.requestSolution() } label: {
                Label("Mostrar a solução", systemImage: "eye")
            }
            .help("Mostrar a solução de referência")
        }
        ToolbarSpacer(.fixed, placement: .primaryAction)
        ToolbarItem(placement: .primaryAction) {
            Button { session.runTests() } label: {
                HStack(spacing: 6) {
                    Label("Testar", systemImage: "play.fill").labelStyle(.titleAndIcon)
                    KeyHint(keys: "⌘↩")
                }
            }
            .buttonStyle(.glassProminent)
            .tint(Theme.accent)
            .disabled(app.runner == nil)
            .accessibilityLabel("Testar")
            .help("Compilar e rodar todos os testes (⌘↩)")
        }
    }
}

private struct ExerciseHeader: View {
    @Environment(AppModel.self) private var app
    let session: ExerciseSession

    var body: some View {
        let exercise = session.exercise
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                LabelText(eyebrow, color: Theme.link)
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(exercise.title).font(Theme.screenTitle).foregroundStyle(Theme.text).lineLimit(1)
                    Text(exercise.concept)
                        .font(.body)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                        .help(exercise.concept)
                }
            }
            Spacer(minLength: 12)
            status
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    private var eyebrow: String {
        let all = app.course.exercises
        let n = (all.firstIndex(of: session.exercise) ?? 0) + 1
        return "\(session.exercise.kind.label) · \(session.exercise.fileName) · \(n) de \(all.count)"
    }

    @ViewBuilder private var status: some View {
        let saved = session.progress
        if session.running {
            Pill(text: "Compilando", color: Theme.secondary, symbol: "circle.dotted")
        } else if session.finishedOnce, !session.compiles {
            Pill(text: "Não compila", color: Theme.fail, symbol: "exclamationmark.triangle.fill")
        } else if session.allPassed || (!session.finishedOnce && saved.solved) {
            Pill(text: "Resolvido", color: Theme.pass, symbol: "checkmark")
        } else if session.finishedOnce, session.failure == nil {
            Pill(text: "\(session.passedCount) de \(session.total) testes", color: Theme.warn)
        } else if saved.total > 0 {
            Pill(text: "\(saved.passed) de \(saved.total) testes", color: Theme.warn)
        } else {
            Pill(text: session.total == 1 ? "1 teste" : "\(session.total) testes", color: Theme.secondary)
        }
    }
}

private struct SolutionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.textScale) private var scale
    let session: ExerciseSession

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 3) {
                LabelText("Solução de referência")
                Text(session.exercise.title).font(.title2.weight(.semibold)).foregroundStyle(Theme.text)
            }
            ScrollView {
                Text(CodePalette.attributed(session.exercise.solution, size: 12.5 * scale))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
            }
            .card(radius: Theme.innerRadius, fill: Theme.panel)
            .frame(height: codeHeight)
            HStack {
                Button {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(session.exercise.solution, forType: .string)
                } label: { Label("Copiar", systemImage: "doc.on.doc") }
                Spacer()
                Button("Fechar") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Carregar no editor") {
                    session.loadSolution()
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .help("Troca o seu código pela solução")
            }
        }
        .padding(20)
        .frame(width: 680)
    }

    /// Do tamanho do código, até o ponto em que ele passa a rolar: a altura fixa de antes
    /// deixava metade da folha vazia nas soluções curtas.
    private var codeHeight: CGFloat {
        let lines = session.exercise.solution.split(separator: "\n", omittingEmptySubsequences: false).count
        return min(max(CGFloat(lines) * 12.5 * scale * 1.25 + 28, 140), 460)
    }
}

extension FocusedValues {
    /// O exercício aberto na janela da frente, publicado pela `ExerciseView`.
    @Entry var exercise: ExerciseSession?
    /// O Rascunho, quando ele é a tela aberta.
    @Entry var playground: Playground?
}

/// Os menus Exercício e Rascunho. Fora da tela deles os itens ficam desligados, e um item
/// desligado deixa o ⌘↩ passar para o outro.
struct ExerciseCommands: Commands {
    @FocusedValue(\.exercise) private var session
    @FocusedValue(\.playground) private var playground

    var body: some Commands {
        CommandMenu("Exercício") {
            Button("Testar") { session?.runTests() }
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(session == nil)
            Divider()
            Button("Restaurar o código inicial…") { session?.requestReset() }
                .disabled(session?.canReset != true)
            Button("Mostrar a solução") { session?.requestSolution() }
                .disabled(session == nil)
            Button("Ler o capítulo") { session?.showChapter() }
                .disabled(session == nil)
            Divider()
            Button("Exercício anterior") { session?.showPrevious() }
                .keyboardShortcut("[", modifiers: .command)
                .disabled(session?.previousExercise == nil)
            Button("Próximo exercício") { session?.showNext() }
                .keyboardShortcut("]", modifiers: .command)
                .disabled(session?.nextExercise == nil)
        }
        CommandMenu("Rascunho") {
            Button("Executar") { playground?.run() }
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(playground == nil)
        }
    }
}
