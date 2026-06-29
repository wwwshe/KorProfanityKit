/// 최종 욕설 판별을 만든 구성 요소.
public enum DecisionSource: Sendable, Equatable {
    /// 룰 엔진만 사용. AI가 호출되지 않았거나 결과가 반영되지 않았습니다.
    case ruleEngine

    /// AI가 최종 판별을 결정했습니다.
    case aiClassifier

    /// 룰 엔진과 AI 분류기를 모두 참고해 결과를 만들었습니다.
    case merged
}
