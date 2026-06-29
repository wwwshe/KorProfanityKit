/// 욕설 검사 결과.
public struct ProfanityResult: Sendable, Equatable {
    public let isProfane: Bool
    public let score: Double
    public let category: Category
    public let reason: String?
    public let confidence: Double
    public let matchedTerms: [String]
    public let source: DecisionSource

    public init(
        isProfane: Bool,
        score: Double,
        category: Category,
        reason: String? = nil,
        confidence: Double = 1.0,
        matchedTerms: [String] = [],
        source: DecisionSource = .ruleEngine
    ) {
        self.isProfane = isProfane
        self.score = score
        self.category = category
        self.reason = reason
        self.confidence = confidence
        self.matchedTerms = matchedTerms
        self.source = source
    }

    public static let clean = ProfanityResult(
        isProfane: false,
        score: 0,
        category: .clean,
        reason: nil,
        confidence: 1.0,
        source: .ruleEngine
    )
}
