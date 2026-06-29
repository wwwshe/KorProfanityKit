import KorProfanityKit
import XCTest

/// 확장 욕설 사전 통합 테스트
final class ProfanityDictionaryTests: XCTestCase {
    private let engine = RuleEngine()

    // MARK: - 카테고리별 확장 사전

    func testProfanityWords() {
        assertCases(TestFixtures.profanityWords)
    }

    func testInsultWords() {
        assertCases(TestFixtures.insultWords)
    }

    func testViolenceWords() {
        assertCases(TestFixtures.violenceWords)
    }

    func testExtendedEvasionVariants() {
        assertCases(TestFixtures.extendedEvasionVariants)
    }

    // MARK: - 통합 커버리지

    func testAllProfanityCasesAreDetected() {
        let cases = TestFixtures.allProfanityCases
        XCTAssertGreaterThanOrEqual(cases.count, 40, "욕설 테스트 케이스가 40개 이상이어야 합니다")

        var failures: [String] = []
        for testCase in cases {
            let result = engine.evaluate(testCase.input)
            if result.isProfane != testCase.expectedProfane {
                failures.append("[\(testCase.description)] \"\(testCase.input)\" → expected \(testCase.expectedProfane), got \(result.isProfane)")
            }
        }

        XCTAssertTrue(failures.isEmpty, "Failures:\n" + failures.joined(separator: "\n"))
    }

    func testAllCleanCasesPass() {
        let cases = TestFixtures.allCleanCases

        var failures: [String] = []
        for testCase in cases {
            let result = engine.evaluate(testCase.input)
            if result.isProfane {
                failures.append("[\(testCase.description)] \"\(testCase.input)\" → falsely detected as \(result.category)")
            }
        }

        XCTAssertTrue(failures.isEmpty, "False positives:\n" + failures.joined(separator: "\n"))
    }

    func testProfanityDetectionRate() {
        let cases = TestFixtures.allProfanityCases
        let detected = cases.filter { engine.evaluate($0.input).isProfane }.count
        let rate = Double(detected) / Double(cases.count)

        XCTAssertGreaterThanOrEqual(rate, 0.95, "탐지율 95% 이상 (detected \(detected)/\(cases.count))")
    }

    func testCleanPassRate() {
        let cases = TestFixtures.allCleanCases
        let passed = cases.filter { !engine.evaluate($0.input).isProfane }.count
        let rate = Double(passed) / Double(cases.count)

        XCTAssertGreaterThanOrEqual(rate, 0.95, "정상 통과율 95% 이상 (passed \(passed)/\(cases.count))")
    }

    // MARK: - 카테고리 분포 검증

    func testCategoryDistribution() {
        let profanityCount = TestFixtures.allProfanityCases.filter { $0.expectedCategory == .profanity }.count
        let insultCount = TestFixtures.allProfanityCases.filter { $0.expectedCategory == .insult }.count
        let violenceCount = TestFixtures.allProfanityCases.filter { $0.expectedCategory == .violence }.count
        let sexualCount = TestFixtures.allProfanityCases.filter { $0.expectedCategory == .sexual }.count

        XCTAssertGreaterThan(profanityCount, 5)
        XCTAssertGreaterThan(insultCount, 10)
        XCTAssertGreaterThan(violenceCount, 1)
        XCTAssertGreaterThan(sexualCount, 0)
    }

    // MARK: - helper

    private func assertCases(_ cases: [TestFixtures.ProfanityCase]) {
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
