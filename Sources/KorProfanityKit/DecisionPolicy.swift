/// 룰 엔진과 AI 분류기 결과를 어떻게 합칠지 결정하는 정책.
public enum DecisionPolicy: Sendable, Equatable {
    /// 룰 엔진만으로 판정합니다. AI는 사용하지 않습니다.
    case rule

    /// 룰 엔진과 AI 결과를 함께 평가해 최종 판정을 합칩니다.
    ///
    /// 두 결과가 일치하면 그대로, 엇갈리면 AI 판단으로 덮어씁니다.
    case aiConfirm
}
