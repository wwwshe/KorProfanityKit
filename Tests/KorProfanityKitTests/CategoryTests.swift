import KorProfanityKit
import XCTest

final class CategoryTests: XCTestCase {
    func testCleanIsNotProfane() {
        XCTAssertFalse(Category.clean.isProfane)
    }

    func testAllHarmfulCategoriesAreProfane() {
        let harmful: [KorProfanityKit.Category] = [.profanity, .insult, .hate, .sexual, .violence, .spam]
        for category in harmful {
            XCTAssertTrue(category.isProfane, "\(category) should be profane")
        }
    }

    func testProfanityResultCleanFactory() {
        let result = ProfanityResult.clean
        XCTAssertFalse(result.isProfane)
        XCTAssertEqual(result.category, .clean)
        XCTAssertEqual(result.score, 0)
        XCTAssertEqual(result.confidence, 1.0)
    }
}
