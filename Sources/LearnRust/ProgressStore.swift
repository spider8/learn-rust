import Foundation
import Observation

/// O que fica salvo de cada exercício.
struct ExerciseProgress: Codable, Equatable {
    /// O código do aluno; sem ele, vale o código inicial.
    var code: String?
    var solved = false
    var passed = 0
    var total = 0
    var hintsShown = 0
    var sawSolution = false
    /// Nos exercícios de previsão, o `id` da opção respondida.
    var prediction: String?

    init() {}

    init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        code = try c.decodeIfPresent(String.self, forKey: .code)
        solved = try c.decodeIfPresent(Bool.self, forKey: .solved) ?? false
        passed = try c.decodeIfPresent(Int.self, forKey: .passed) ?? 0
        total = try c.decodeIfPresent(Int.self, forKey: .total) ?? 0
        hintsShown = try c.decodeIfPresent(Int.self, forKey: .hintsShown) ?? 0
        sawSolution = try c.decodeIfPresent(Bool.self, forKey: .sawSolution) ?? false
        prediction = try c.decodeIfPresent(String.self, forKey: .prediction)
    }
}

struct SavedState: Codable {
    var exercises: [String: ExerciseProgress] = [:]
    var lastRoute: String?
    /// Os capítulos lidos até o fim.
    var chapters: Set<String> = []
    /// O código do Rascunho.
    var playground: String?

    init() {}

    /// Campo que falta no arquivo fica com o valor padrão: o progresso de uma versão anterior
    /// do app continua valendo quando o estado ganha campos novos.
    init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        exercises = try c.decodeIfPresent([String: ExerciseProgress].self, forKey: .exercises) ?? [:]
        lastRoute = try c.decodeIfPresent(String.self, forKey: .lastRoute)
        chapters = try c.decodeIfPresent(Set<String>.self, forKey: .chapters) ?? []
        playground = try c.decodeIfPresent(String.self, forKey: .playground)
    }
}

/// Progresso em ~/Library/Application Support/LearnRust/progresso.json.
@MainActor
@Observable
final class ProgressStore {
    private(set) var state: SavedState
    private let url: URL
    @ObservationIgnored private var saveTask: Task<Void, Never>?

    init(url: URL = ProgressStore.defaultURL) {
        self.url = url
        if let data = try? Data(contentsOf: url), let saved = try? JSONDecoder().decode(SavedState.self, from: data) {
            state = saved
        } else {
            state = SavedState()
        }
    }

    static var defaultURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("LearnRust/progresso.json")
    }

    func progress(_ id: String) -> ExerciseProgress { state.exercises[id] ?? ExerciseProgress() }

    func update(_ id: String, _ change: (inout ExerciseProgress) -> Void) {
        var p = progress(id)
        change(&p)
        guard p != state.exercises[id] else { return }
        state.exercises[id] = p
        scheduleSave()
    }

    var lastRoute: String? {
        get { state.lastRoute }
        set {
            guard newValue != state.lastRoute else { return }
            state.lastRoute = newValue
            scheduleSave()
        }
    }

    var playground: String? {
        get { state.playground }
        set {
            guard newValue != state.playground else { return }
            state.playground = newValue
            scheduleSave()
        }
    }

    func isRead(_ chapter: String) -> Bool { state.chapters.contains(chapter) }

    func markRead(_ chapter: String) {
        guard state.chapters.insert(chapter).inserted else { return }
        scheduleSave()
    }

    func resetAll() {
        state = SavedState()
        scheduleSave()
    }

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task { [state, url] in
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled else { return }
            try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            if let data = try? JSONEncoder().encode(state) { try? data.write(to: url, options: .atomic) }
        }
    }
}
