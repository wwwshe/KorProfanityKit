/// 욕설 검사 결과의 분류 카테고리.
public enum Category: Sendable, Equatable {
    case clean
    case profanity
    case insult
    case hate
    case sexual
    case violence
    case spam

    public var isProfane: Bool {
        self != .clean
    }
}
