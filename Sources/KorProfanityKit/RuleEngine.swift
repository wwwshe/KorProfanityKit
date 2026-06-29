import Foundation

struct RuleMatch: Equatable {
    let term: String
    let category: Category
    let score: Double
}

/// 사전·패턴 기반 욕설 탐지 엔진.
public struct RuleEngine: Sendable {
    private let normalizer = TextNormalizer()
    private var wordEntries: [(term: String, category: Category, score: Double)]
    private var chosungEntries: [(pattern: String, category: Category, score: Double)]
    private var ignoreTerms: Set<String>

    public init(
        customWords: [String] = [],
        customCategories: [String: Category] = [:],
        ignoreWords: [String] = []
    ) {
        self.wordEntries = Self.defaultWordEntries()
        self.chosungEntries = Self.defaultChosungEntries()
        self.ignoreTerms = Set(ignoreWords.map { TextNormalizer().compact($0) })

        for word in customWords {
            let category = customCategories[word] ?? .profanity
            addWordEntry(word, category: category)
        }
    }

    public mutating func add(words: [String], category: Category = .profanity) {
        for word in words {
            addWordEntry(word, category: category)
        }
    }

    public mutating func ignore(words: [String]) {
        for word in words {
            ignoreTerms.insert(normalizer.compact(word))
        }
    }

    public func evaluate(_ text: String) -> ProfanityResult {
        let compactText = normalizer.compact(text)
        let chosungText = normalizer.extractStandaloneJamo(text)

        if ignoreTerms.contains(compactText) {
            return .clean
        }

        var matches: [RuleMatch] = []

        for entry in wordEntries {
            let normalizedTerm = normalizer.compact(entry.term)
            if normalizedTerm.isEmpty { continue }
            if ignoreTerms.contains(normalizedTerm) { continue }

            if compactText.contains(normalizedTerm) {
                matches.append(RuleMatch(term: entry.term, category: entry.category, score: entry.score))
            }
        }

        for entry in chosungEntries {
            if ignoreTerms.contains(entry.pattern) { continue }

            if chosungText.contains(entry.pattern) {
                matches.append(RuleMatch(term: entry.pattern, category: entry.category, score: entry.score))
            }
        }

        guard let best = matches.max(by: { $0.score < $1.score }) else {
            return ProfanityResult(
                isProfane: false,
                score: 0,
                category: .clean,
                reason: nil,
                confidence: 0.4,
                matchedTerms: []
            )
        }

        return ProfanityResult(
            isProfane: true,
            score: best.score,
            category: best.category,
            reason: "Matched rule: \(best.term)",
            confidence: min(1.0, best.score),
            matchedTerms: matches.map(\.term)
        )
    }

    private mutating func addWordEntry(_ word: String, category: Category) {
        let normalized = normalizer.compact(word)
        guard !normalized.isEmpty else { return }

        wordEntries.removeAll { normalizer.compact($0.term) == normalized }
        wordEntries.append((term: word, category: category, score: 0.95))
    }

    private static func defaultWordEntries() -> [(term: String, category: Category, score: Double)] {
        [
            // 욕설
            ("시발", .profanity, 0.98),
            ("씨발", .profanity, 0.98),
            ("씨팔", .profanity, 0.95),
            ("씹", .profanity, 0.96),
            ("지랄", .profanity, 0.95),
            ("존나", .profanity, 0.88),
            ("좆", .sexual, 0.98),
            ("좆같", .sexual, 0.95),

            // 모욕
            ("병신", .insult, 0.97),
            ("븅신", .insult, 0.95),
            ("ㅄ", .insult, 0.9),
            ("개새끼", .insult, 0.98),
            ("씹새끼", .insult, 0.98),
            ("새끼", .insult, 0.75),
            ("꺼져", .insult, 0.9),
            ("닥쳐", .insult, 0.92),
            ("엿먹어", .insult, 0.93),
            ("개같", .insult, 0.85),
            ("등신", .insult, 0.9),
            ("멍청이", .insult, 0.85),
            ("또라이", .insult, 0.88),
            ("창년", .insult, 0.95),
            ("창놈", .insult, 0.95),
            ("미친놈", .insult, 0.95),
            ("미친년", .insult, 0.95),
            ("미친새끼", .insult, 0.97),
            ("씨발년", .insult, 0.99),
            ("씨발놈", .insult, 0.99),

            // 폭력
            ("죽여", .violence, 0.85),
            ("죽어버려", .violence, 0.92),
            ("때려죽", .violence, 0.9),
        ]
    }

    private static func defaultChosungEntries() -> [(pattern: String, category: Category, score: Double)] {
        [
            ("ㅅㅂ", .profanity, 0.92),
            ("ㅆㅂ", .profanity, 0.94),
            ("ㅂㅅ", .insult, 0.93),
            ("ㅈㄹ", .profanity, 0.9),
            ("ㅈㄴ", .profanity, 0.85),
            ("ㄱㅅㄲ", .insult, 0.9),
            ("ㅆㅅㄲ", .insult, 0.9),
            ("ㅄ", .insult, 0.9),
            ("ㄷㅊ", .insult, 0.88),
        ]
    }
}
