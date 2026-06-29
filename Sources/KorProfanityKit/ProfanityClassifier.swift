/// Foundation Models 연동 시 AI 분류 결과.
public struct ClassificationResult: Sendable, Equatable {
    public let category: Category
    public let score: Double
    public let reason: String?

    public init(category: Category, score: Double, reason: String? = nil) {
        self.category = category
        self.score = score
        self.reason = reason
    }
}

/// 선택적 AI 기반 욕설 분류기 프로토콜.
public protocol ProfanityClassifier: Sendable {
    var isAvailable: Bool { get }
    func classify(text: String) async throws -> ClassificationResult
}
