import Foundation

/// 고성능 한국어 욕설 필터. 선택적으로 AI 기반 분류를 지원합니다.
public struct ProfanityFilter: Sendable {
    private var ruleEngine: RuleEngine
    private let decisionPolicy: DecisionPolicy
    private let classifier: (any ProfanityClassifier)?
    private let debug: Bool

    /// `decisionPolicy`가 `.aiConfirm`이고 classifier가 주입된 경우에만 AI 분류가 실행됩니다.
    ///
    /// `ruleEngine`을 직접 주입하면 패키지 밖에서 커스텀 사전·예외 단어를 구성할 수 있습니다.
    public init(
        debug: Bool = false,
        decisionPolicy: DecisionPolicy = .rule,
        ruleEngine: RuleEngine = RuleEngine(),
        classifier: (any ProfanityClassifier)? = nil
    ) {
        self.ruleEngine = ruleEngine
        self.debug = debug
        self.decisionPolicy = decisionPolicy
        self.classifier = classifier
    }

    /// 욕설을 검사합니다. `decisionPolicy`에 따라 룰 엔진만 쓸지 AI까지 쓸지 내부에서 결정합니다.
    ///
    /// - `.rule`: 룰 엔진만으로 판정합니다.
    /// - `.aiConfirm`: 룰 엔진과 AI 결과를 합쳐 판정합니다. classifier가 없거나
    ///   모델을 사용할 수 없으면 룰 엔진 결과로 fallback 합니다.
    public func check(_ text: String) async throws -> ProfanityResult {
        if debug {
            ProfanityDebug.log(debug, """
            check(text:)
              input: \(text)
              policy: \(decisionPolicy.debugLabel)
              classifier: \(classifier == nil ? "nil" : (classifier?.isAvailable == true ? "available" : "unavailable"))
            """)
        }

        let ruleResult = ruleEngine.evaluate(text)
        ProfanityDebug.logResult(debug, label: "rule engine", result: ruleResult)

        guard decisionPolicy == .aiConfirm else {
            ProfanityDebug.log(debug, "AI skipped — policy is .rule")
            ProfanityDebug.logResult(debug, label: "final", result: ruleResult)
            return ruleResult
        }

        guard let classifier else {
            ProfanityDebug.log(debug, "AI skipped — no classifier injected")
            ProfanityDebug.logResult(debug, label: "final", result: ruleResult)
            return ruleResult
        }

        guard classifier.isAvailable else {
            ProfanityDebug.log(debug, "AI skipped — classifier unavailable")
            ProfanityDebug.logResult(debug, label: "final", result: ruleResult)
            return ruleResult
        }

        ProfanityDebug.log(debug, "AI classification started")

        let aiResult: ClassificationResult
        do {
            aiResult = try await classifier.classify(text: text)
        } catch {
            // 안전 가드레일 등으로 AI 호출이 실패하면 룰 엔진 결과로 fallback 합니다.
            ProfanityDebug.log(debug, "AI failed — falling back to rule engine: \(error.localizedDescription)")
            ProfanityDebug.logResult(debug, label: "final", result: ruleResult)
            return ruleResult
        }

        ProfanityDebug.logClassification(debug, label: "AI classifier", result: aiResult)

        let finalResult = merge(ruleResult: ruleResult, aiResult: aiResult)
        ProfanityDebug.logResult(debug, label: "final", result: finalResult)
        return finalResult
    }

    public mutating func add(words: [String], category: Category = .profanity) {
        ruleEngine.add(words: words, category: category)
        ProfanityDebug.log(debug, "custom words added: \(words.joined(separator: ", "))")
    }

    public mutating func ignore(words: [String]) {
        ruleEngine.ignore(words: words)
        ProfanityDebug.log(debug, "ignore words added: \(words.joined(separator: ", "))")
    }

    /// 룰 엔진 결과와 AI 결과를 합쳐 최종 판정을 만듭니다.
    ///
    /// - 둘 다 욕설: 욕설 (merged)
    /// - 둘 다 정상: 정상 (merged)
    /// - 엇갈림: AI 판단으로 덮어씀 (aiClassifier)
    private func merge(
        ruleResult: ProfanityResult,
        aiResult: ClassificationResult
    ) -> ProfanityResult {
        switch (ruleResult.isProfane, aiResult.category.isProfane) {
        case (true, true):
            return ProfanityResult(
                isProfane: true,
                score: max(ruleResult.score, aiResult.score),
                category: aiResult.category,
                reason: aiResult.reason ?? ruleResult.reason,
                confidence: max(ruleResult.confidence, aiResult.score),
                matchedTerms: ruleResult.matchedTerms,
                source: .merged
            )

        case (false, false):
            return ProfanityResult(
                isProfane: false,
                score: aiResult.score,
                category: .clean,
                reason: aiResult.reason,
                confidence: aiResult.score,
                matchedTerms: ruleResult.matchedTerms,
                source: .merged
            )

        case (false, true):
            return ProfanityResult(
                isProfane: true,
                score: aiResult.score,
                category: aiResult.category,
                reason: aiResult.reason,
                confidence: aiResult.score,
                matchedTerms: ruleResult.matchedTerms,
                source: .aiClassifier
            )

        case (true, false):
            return ProfanityResult(
                isProfane: false,
                score: aiResult.score,
                category: .clean,
                reason: aiResult.reason,
                confidence: aiResult.score,
                matchedTerms: ruleResult.matchedTerms,
                source: .aiClassifier
            )
        }
    }
}

private extension DecisionPolicy {
    var debugLabel: String {
        switch self {
        case .rule: "rule"
        case .aiConfirm: "aiConfirm"
        }
    }
}
