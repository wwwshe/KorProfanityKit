import KorProfanityKit
import XCTest

final class MockClassifier: ProfanityClassifier {
    let available: Bool
    let result: ClassificationResult

    init(available: Bool, result: ClassificationResult) {
        self.available = available
        self.result = result
    }

    var isAvailable: Bool { available }

    func classify(text: String) async throws -> ClassificationResult {
        result
    }
}

final class DecisionPolicyTests: XCTestCase {
    private let insultAI = ClassificationResult(category: .insult, score: 0.88, reason: "AI insult")
    private let cleanAI = ClassificationResult(category: .clean, score: 0.96, reason: "AI clean")

    // MARK: - .rule 정책

    func testRulePolicyIgnoresClassifier() async throws {
        let filter = ProfanityFilter(
            decisionPolicy: .rule,
            classifier: MockClassifier(available: true, result: insultAI)
        )

        // 룰이 clean이면 AI가 욕설이라 해도 호출하지 않음
        let result = try await filter.check("오늘 날씨가 좋다")
        XCTAssertFalse(result.isProfane)
        XCTAssertEqual(result.source, .ruleEngine)
    }

    func testRulePolicyKeepsRuleProfanity() async throws {
        let filter = ProfanityFilter(
            decisionPolicy: .rule,
            classifier: MockClassifier(available: true, result: cleanAI)
        )

        let result = try await filter.check("ㅅㅂ")
        XCTAssertTrue(result.isProfane)
        XCTAssertEqual(result.reason, "Matched rule: ㅅㅂ")
        XCTAssertEqual(result.source, .ruleEngine)
    }

    func testRuleIsDefaultPolicy() async throws {
        let filter = ProfanityFilter(
            classifier: MockClassifier(available: true, result: insultAI)
        )

        let result = try await filter.check("오늘 날씨가 좋다")
        XCTAssertFalse(result.isProfane)
        XCTAssertEqual(result.source, .ruleEngine)
    }

    // MARK: - .aiConfirm 정책 (merge)

    func testAIConfirmBothProfane() async throws {
        let filter = ProfanityFilter(
            decisionPolicy: .aiConfirm,
            classifier: MockClassifier(available: true, result: insultAI)
        )

        let result = try await filter.check("미친놈")
        XCTAssertTrue(result.isProfane)
        XCTAssertEqual(result.category, .insult)
        XCTAssertEqual(result.source, .merged)
    }

    func testAIConfirmBothClean() async throws {
        let filter = ProfanityFilter(
            decisionPolicy: .aiConfirm,
            classifier: MockClassifier(available: true, result: cleanAI)
        )

        let result = try await filter.check("오늘 날씨가 좋다")
        XCTAssertFalse(result.isProfane)
        XCTAssertEqual(result.category, .clean)
        XCTAssertEqual(result.source, .merged)
    }

    func testAIConfirmRuleProfaneButAICleanDeescalates() async throws {
        let filter = ProfanityFilter(
            decisionPolicy: .aiConfirm,
            classifier: MockClassifier(available: true, result: cleanAI)
        )

        // 룰=욕설, AI=정상 → AI 판단으로 정상 처리
        let result = try await filter.check("ㅅㅂ")
        XCTAssertFalse(result.isProfane)
        XCTAssertEqual(result.reason, "AI clean")
        XCTAssertEqual(result.source, .aiClassifier)
    }

    func testAIConfirmRuleCleanButAIProfaneEscalates() async throws {
        let filter = ProfanityFilter(
            decisionPolicy: .aiConfirm,
            classifier: MockClassifier(available: true, result: insultAI)
        )

        // 룰=정상, AI=욕설 → AI 판단으로 욕설 처리
        let result = try await filter.check("너 사람 맞냐")
        XCTAssertTrue(result.isProfane)
        XCTAssertEqual(result.category, .insult)
        XCTAssertEqual(result.reason, "AI insult")
        XCTAssertEqual(result.source, .aiClassifier)
    }

    // MARK: - classifier 사용 불가 시 fallback

    func testAIConfirmFallsBackWhenClassifierUnavailable() async throws {
        let filter = ProfanityFilter(
            decisionPolicy: .aiConfirm,
            classifier: MockClassifier(available: false, result: cleanAI)
        )

        let result = try await filter.check("ㅅㅂ")
        XCTAssertTrue(result.isProfane)
        XCTAssertEqual(result.source, .ruleEngine)
    }

    func testAIConfirmFallsBackWithoutClassifier() async throws {
        let filter = ProfanityFilter(decisionPolicy: .aiConfirm)

        let result = try await filter.check("오늘 날씨가 좋다")
        XCTAssertFalse(result.isProfane)
        XCTAssertEqual(result.source, .ruleEngine)
    }
}
