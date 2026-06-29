import Foundation
import FoundationModels
import KorProfanityKit

@available(iOS 26.0, macOS 26.0, *)
public struct FoundationModelClassifier: ProfanityClassifier {
    private let model: SystemLanguageModel
    private let instructions: String

    public init(
        model: SystemLanguageModel = SystemLanguageModel(guardrails: .permissiveContentTransformations),
        instructions: String? = nil
    ) {
        self.model = model
        self.instructions = instructions ?? Self.defaultInstructions
    }

    public var isAvailable: Bool {
        model.isAvailable
    }

    public func classify(text: String) async throws -> ClassificationResult {
        let session = LanguageModelSession(model: model, instructions: instructions)

        // guided generation은 항상 기본 가드레일이 적용되므로, 완화 모드가 동작하도록
        // String 응답을 받아 직접 파싱합니다.
        let prompt = """
        다음 한국어 문장의 유해성을 분류하세요.
        아래 JSON 한 줄로만 답하세요. 다른 설명은 출력하지 마세요.
        {"category":"clean|profanity|insult|hate|sexual|violence|spam 중 하나","score":0.0~1.0 숫자,"reason":"한국어 한 문장"}

        문장: \(text)
        """

        let response = try await session.respond(to: prompt)
        return try parse(response.content)
    }

    private func parse(_ raw: String) throws -> ClassificationResult {
        guard
            let jsonString = Self.extractJSONObject(from: raw),
            let data = jsonString.data(using: .utf8),
            let decoded = try? JSONDecoder().decode(RawClassification.self, from: data)
        else {
            throw ClassifierError.unparseableResponse(raw)
        }

        let category = mapCategory(decoded.category)
        return ClassificationResult(
            category: category,
            score: min(1.0, max(0.0, decoded.score ?? 0.5)),
            reason: koreanReason(decoded.reason ?? "", category: category)
        )
    }

    private func mapCategory(_ raw: String) -> KorProfanityKit.Category {
        switch raw.lowercased() {
        case "profanity": .profanity
        case "insult": .insult
        case "hate": .hate
        case "sexual": .sexual
        case "violence", "threat": .violence
        case "spam": .spam
        default: .clean
        }
    }

    private func koreanReason(_ raw: String, category: KorProfanityKit.Category) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty, trimmed.containsHangul {
            return trimmed
        }
        return Self.defaultKoreanReason(for: category)
    }

    /// 응답 문자열에서 첫 번째 JSON 객체(`{ ... }`)만 추출합니다.
    private static func extractJSONObject(from raw: String) -> String? {
        guard
            let start = raw.firstIndex(of: "{"),
            let end = raw.lastIndex(of: "}"),
            start < end
        else {
            return nil
        }
        return String(raw[start...end])
    }

    private static func defaultKoreanReason(for category: KorProfanityKit.Category) -> String {
        switch category {
        case .clean: "정상 문장으로 판단했습니다."
        case .profanity: "욕설 표현이 포함된 것으로 판단했습니다."
        case .insult: "모욕적 표현이 포함된 것으로 판단했습니다."
        case .hate: "혐오 표현이 포함된 것으로 판단했습니다."
        case .sexual: "성적 표현이 포함된 것으로 판단했습니다."
        case .violence: "폭력·위협 표현이 포함된 것으로 판단했습니다."
        case .spam: "스팸성 표현이 포함된 것으로 판단했습니다."
        }
    }

    private static let defaultInstructions = """
    당신은 한국어 콘텐츠 검열 분류기입니다.
    입력 문장이 정상인지, 욕설·모욕·혐오·성적·폭력·스팸인지 판별하는 것이 목적입니다.
    맥락을 고려하세요. "미친 성능이다" 같은 칭찬은 정상입니다.

    출력 규칙:
    - 반드시 요청한 JSON 형식 한 줄로만 답합니다.
    - reason은 한국어 한 문장으로만 작성합니다. 영어를 사용하지 마세요.
    """
}

/// 모델 응답 파싱용 내부 표현.
private struct RawClassification: Decodable {
    let category: String
    let score: Double?
    let reason: String?
}

@available(iOS 26.0, macOS 26.0, *)
enum ClassifierError: Error {
    case unparseableResponse(String)
}

private extension String {
    var containsHangul: Bool {
        unicodeScalars.contains { scalar in
            switch scalar.value {
            case 0xAC00...0xD7A3, 0x1100...0x11FF, 0x3130...0x318F:
                true
            default:
                false
            }
        }
    }
}

@available(iOS 26.0, macOS 26.0, *)
public extension ProfanityFilter {
    /// iOS 26+에서 온디바이스 Foundation Models를 사용하는 필터를 생성합니다.
    static func withFoundationModels(
        debug: Bool = false,
        decisionPolicy: DecisionPolicy = .aiConfirm,
        ruleEngine: RuleEngine = RuleEngine()
    ) -> ProfanityFilter {
        ProfanityFilter(
            debug: debug,
            decisionPolicy: decisionPolicy,
            ruleEngine: ruleEngine,
            classifier: FoundationModelClassifier()
        )
    }
}
