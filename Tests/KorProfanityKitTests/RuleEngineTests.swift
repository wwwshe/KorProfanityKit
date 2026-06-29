import KorProfanityKit
import XCTest

final class RuleEngineTests: XCTestCase {
    private let engine = RuleEngine()

    // MARK: - 파라미터화된 스펙 케이스

    func testEvasionVariantsAreDetected() {
        assertCases(TestFixtures.evasionVariants, engine: engine)
    }

    func testCleanSentencesPass() {
        assertCases(TestFixtures.cleanSentences, engine: engine)
    }

    func testCategorizedProfanity() {
        assertCases(TestFixtures.categorizedProfanity, engine: engine)
    }

    func testChosungPatterns() {
        assertCases(TestFixtures.chosungPatterns, engine: engine)
    }

    func testEmbeddedProfanityInSentence() {
        assertCases(TestFixtures.embeddedProfanity, engine: engine)
    }

    // MARK: - confidence / score

    func testCleanTextHasLowConfidence() {
        let result = engine.evaluate("오늘 날씨가 좋다")
        XCTAssertFalse(result.isProfane)
        XCTAssertEqual(result.category, .clean)
        XCTAssertEqual(result.score, 0)
        XCTAssertLessThan(result.confidence, 0.7)
        XCTAssertTrue(result.matchedTerms.isEmpty)
    }

    func testProfanityHasHighConfidence() {
        let result = engine.evaluate("시발")
        XCTAssertTrue(result.isProfane)
        XCTAssertGreaterThanOrEqual(result.confidence, 0.7)
        XCTAssertGreaterThanOrEqual(result.score, 0.9)
    }

    func testHigherScoreWinsWhenMultipleTermsMatch() {
        // "개새끼" 안에 "새끼"도 포함되지만 더 높은 score의 개새끼가 선택됨
        let result = engine.evaluate("개새끼")
        XCTAssertTrue(result.matchedTerms.contains("개새끼"))
        XCTAssertGreaterThanOrEqual(result.score, 0.95)
    }

    func testReasonContainsMatchedTerm() {
        let result = engine.evaluate("ㅅㅂ")
        XCTAssertEqual(result.reason, "Matched rule: ㅅㅂ")
    }

    // MARK: - ignore list

    func testIgnoreListBypassesExactMatch() {
        let engine = RuleEngine(ignoreWords: ["병신년"])
        XCTAssertFalse(engine.evaluate("병신년").isProfane)
    }

    func testIgnoreCanBeAddedAtRuntime() {
        var engine = RuleEngine()
        engine.ignore(words: ["개발"])
        XCTAssertFalse(engine.evaluate("개발").isProfane)
    }

    func testIgnoreDoesNotBypassPartialMatch() {
        var engine = RuleEngine()
        engine.ignore(words: ["개발"])
        // "개발"만 ignore, "개새끼"는 여전히 탐지
        XCTAssertTrue(engine.evaluate("개새끼").isProfane)
    }

    // MARK: - custom dictionary

    func testCustomDictionaryAddsTerms() {
        var engine = RuleEngine()
        engine.add(words: ["운영자"], category: .spam)
        let result = engine.evaluate("운영자 문의")
        XCTAssertTrue(result.isProfane)
        XCTAssertEqual(result.category, .spam)
    }

    func testCustomDictionaryViaInitializer() {
        let engine = RuleEngine(
            customWords: ["광고"],
            customCategories: ["광고": .spam]
        )
        let result = engine.evaluate("광고 문의합니다")
        XCTAssertTrue(result.isProfane)
        XCTAssertEqual(result.category, .spam)
    }

    func testCustomWordOverridesSameNormalizedEntry() {
        var engine = RuleEngine()
        engine.add(words: ["테스트단어"], category: .hate)
        engine.add(words: ["테스트단어"], category: .spam)
        let result = engine.evaluate("테스트단어")
        XCTAssertEqual(result.category, .spam)
    }

    // MARK: - helpers

    private func assertCases(_ cases: [TestFixtures.ProfanityCase], engine: RuleEngine) {
        for testCase in cases {
            let result = engine.evaluate(testCase.input)
            XCTAssertEqual(
                result.isProfane,
                testCase.expectedProfane,
                "Failed [\(testCase.description)]: \"\(testCase.input)\""
            )
            if let expectedCategory = testCase.expectedCategory {
                XCTAssertEqual(
                    result.category,
                    expectedCategory,
                    "Category mismatch [\(testCase.description)]: \"\(testCase.input)\""
                )
            }
        }
    }
}
