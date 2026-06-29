import KorProfanityKit
import XCTest

final class ProfanityFilterTests: XCTestCase {
    // MARK: - .rule 정책 (기본)

    func testCheckUsesRuleEngineOnlyEvenWithClassifier() async throws {
        let filter = ProfanityFilter(
            classifier: MockClassifier(
                available: true,
                result: ClassificationResult(category: .clean, score: 0.99, reason: "AI")
            )
        )
        let result = try await filter.check("ㅅㅂ")
        XCTAssertTrue(result.isProfane)
        XCTAssertEqual(result.source, .ruleEngine)
    }

    func testCheckCleanAndProfane() async throws {
        let filter = ProfanityFilter()
        let clean = try await filter.check("오늘 날씨 좋다")
        let profane = try await filter.check("시발")
        XCTAssertFalse(clean.isProfane)
        XCTAssertTrue(profane.isProfane)
    }

    func testCheckMatchesRuleEngineForAllFixtures() async throws {
        let filter = ProfanityFilter()
        let allCases = TestFixtures.evasionVariants
            + TestFixtures.cleanSentences
            + TestFixtures.categorizedProfanity

        for testCase in allCases {
            let result = try await filter.check(testCase.input)
            XCTAssertEqual(
                result.isProfane,
                testCase.expectedProfane,
                "check() mismatch: \(testCase.description)"
            )
        }
    }

    func testCheckUsesRuleEngineSource() async throws {
        let result = try await ProfanityFilter().check("ㅅㅂ")
        XCTAssertEqual(result.source, .ruleEngine)
    }

    // MARK: - mutating API

    func testAddWordsThroughFilter() async throws {
        var filter = ProfanityFilter()
        filter.add(words: ["금지어"], category: .spam)
        let result = try await filter.check("금지어입니다")
        XCTAssertTrue(result.isProfane)
        XCTAssertEqual(result.category, .spam)
    }

    func testIgnoreWordsThroughFilter() async throws {
        var filter = ProfanityFilter()
        filter.ignore(words: ["병신년"])
        let result = try await filter.check("병신년")
        XCTAssertFalse(result.isProfane)
    }

    // MARK: - AI fallback (classifier 없음)

    func testCheckWithoutClassifierReturnsRuleResult() async throws {
        let filter = ProfanityFilter(decisionPolicy: .aiConfirm)
        let result = try await filter.check("ㅅㅂ")
        XCTAssertTrue(result.isProfane)
        XCTAssertEqual(result.reason, "Matched rule: ㅅㅂ")
        XCTAssertEqual(result.source, .ruleEngine)
    }

    func testCheckFallsBackForCleanWithoutClassifier() async throws {
        let filter = ProfanityFilter(decisionPolicy: .aiConfirm)
        let result = try await filter.check("오늘 점심 뭐 먹지")
        XCTAssertFalse(result.isProfane)
    }
}
