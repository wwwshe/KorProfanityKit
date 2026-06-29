import Foundation
import KorProfanityKit
import KorProfanityKitFoundationModels

@MainActor
final class ProfanityCheckViewModel: ObservableObject {
    @Published var inputText = "" {
        didSet { evaluate() }
    }

    @Published private(set) var result = ProfanityResult.clean
    @Published private(set) var isChecking = false
    private let filter = ProfanityCheckViewModel.makeFilter()
    private var task: Task<Void, Never>?

    private static func makeFilter() -> ProfanityFilter {
        if #available(iOS 26.0, *) {
            return .withFoundationModels(debug: true)
        }

        return ProfanityFilter(debug: true, decisionPolicy: .aiConfirm)
    }

    func evaluate() {
        let text = inputText
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            task?.cancel()
            isChecking = false
            result = .clean
            return
        }

        task?.cancel()
        isChecking = true
        task = Task { [filter] in
            let evaluated = (try? await filter.check(text)) ?? .clean
            guard !Task.isCancelled else { return }
            result = evaluated
            isChecking = false
        }
    }

    func applySample(_ text: String) {
        inputText = text
    }

    func clear() {
        inputText = ""
        isChecking = false
        result = .clean
    }
}

extension KorProfanityKit.Category {
    var displayName: String {
        switch self {
        case .clean: "정상"
        case .profanity: "욕설"
        case .insult: "모욕"
        case .hate: "혐오"
        case .sexual: "성적"
        case .violence: "폭력"
        case .spam: "스팸"
        }
    }
}

extension ProfanityResult {
    var statusTitle: String {
        isProfane ? "욕설 감지됨" : "정상 문장"
    }

    var statusSymbol: String {
        isProfane ? "exclamationmark.triangle.fill" : "checkmark.circle.fill"
    }
}
