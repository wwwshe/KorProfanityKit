import KorProfanityKit
import XCTest

final class TextNormalizerTests: XCTestCase {
    private let normalizer = TextNormalizer()

    // MARK: - 특수문자 / 공백

    func testRemovesSpecialCharactersBetweenChosung() {
        XCTAssertEqual(normalizer.compact("ㅅ!ㅂ"), "ㅅㅂ")
    }

    func testRemovesHyphensBetweenSyllables() {
        XCTAssertEqual(normalizer.compact("씨---발"), "씨발")
    }

    func testCollapsesWhitespace() {
        XCTAssertEqual(normalizer.compact("시     발"), "시발")
    }

    func testCollapsesNewlinesAndTabs() {
        XCTAssertEqual(normalizer.compact("시\n\t발"), "시발")
    }

    func testLowercasesInput() {
        XCTAssertEqual(normalizer.compact("ABC"), "abc")
    }

    // MARK: - 반복 / filler

    func testCollapsesRepeatedCharacters() {
        XCTAssertEqual(normalizer.compact("씨이이이발"), "씨발")
    }

    func testRemovesInsertedFillerSyllable() {
        XCTAssertEqual(normalizer.compact("씨이발"), "씨발")
    }

    // MARK: - 숫자 치환

    func testNormalizesNumberOneToI() {
        XCTAssertEqual(normalizer.compact("ㅅ1ㅂ"), "ㅅiㅂ")
    }

    func testNormalizesNumberEightToB() {
        XCTAssertEqual(normalizer.compact("8"), "b")
    }

    // MARK: - 초성 vs 단독 자모

    func testExtractChosungFromCompleteSyllables() {
        XCTAssertEqual(normalizer.extractChosung("시발"), "ㅅㅂ")
        XCTAssertEqual(normalizer.extractChosung("미친 성능"), "ㅁㅊㅅㄴ")
    }

    func testExtractStandaloneJamoIgnoresCompleteSyllables() {
        XCTAssertEqual(normalizer.extractStandaloneJamo("시발"), "")
        XCTAssertEqual(normalizer.extractStandaloneJamo("미친 성능이다"), "")
    }

    func testExtractStandaloneJamoFromDirectInput() {
        XCTAssertEqual(normalizer.extractStandaloneJamo("ㅅㅂ"), "ㅅㅂ")
        XCTAssertEqual(normalizer.extractStandaloneJamo("ㅅ!ㅂ"), "ㅅㅂ")
        XCTAssertEqual(normalizer.extractStandaloneJamo("ㅆㅂ"), "ㅆㅂ")
    }

    func testStandaloneJamoDoesNotFalsePositiveOnMichin() {
        // 완성형 "미친"은 단독 자모 추출 시 빈 문자열 → ㅁㅊ 패턴에 걸리지 않음
        XCTAssertTrue(normalizer.extractStandaloneJamo("미친 성능이다").isEmpty)
    }

    // MARK: - 엣지 케이스

    func testEmptyStringReturnsEmpty() {
        XCTAssertEqual(normalizer.compact(""), "")
        XCTAssertEqual(normalizer.normalize(""), "")
        XCTAssertEqual(normalizer.extractChosung(""), "")
        XCTAssertEqual(normalizer.extractStandaloneJamo(""), "")
    }

    func testNonKoreanTextPassesThroughNormalization() {
        XCTAssertEqual(normalizer.compact("swift test"), "swifttest")
    }
}
