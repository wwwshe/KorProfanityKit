import Foundation

enum ProfanityDebug {
    static func log(_ enabled: Bool, _ message: @autoclosure () -> String) {
        guard enabled else { return }
        print("[KorProfanityKit] \(message())")
    }

    static func logResult(_ enabled: Bool, label: String, result: ProfanityResult) {
        guard enabled else { return }

        let matched = result.matchedTerms.isEmpty ? "-" : result.matchedTerms.joined(separator: ", ")
        let reason = result.reason ?? "-"

        log(enabled, """
        \(label)
          profane: \(result.isProfane)
          category: \(result.category)
          score: \(String(format: "%.2f", result.score))
          confidence: \(String(format: "%.2f", result.confidence))
          source: \(result.source)
          matched: \(matched)
          reason: \(reason)
        """)
    }

    static func logClassification(_ enabled: Bool, label: String, result: ClassificationResult) {
        guard enabled else { return }

        let reason = result.reason ?? "-"
        log(enabled, """
        \(label)
          profane: \(result.category.isProfane)
          category: \(result.category)
          score: \(String(format: "%.2f", result.score))
          reason: \(reason)
        """)
    }
}
