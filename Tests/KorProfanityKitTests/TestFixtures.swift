import KorProfanityKit

enum TestFixtures {
    struct ProfanityCase {
        let input: String
        let expectedProfane: Bool
        let expectedCategory: Category?
        let description: String
    }

    /// README / 스펙에 명시된 우회 표현 탐지 케이스
    static let evasionVariants: [ProfanityCase] = [
        ProfanityCase(input: "시발", expectedProfane: true, expectedCategory: .profanity, description: "기본 표기"),
        ProfanityCase(input: "씨발", expectedProfane: true, expectedCategory: .profanity, description: "변형 표기"),
        ProfanityCase(input: "ㅅㅂ", expectedProfane: true, expectedCategory: .profanity, description: "초성"),
        ProfanityCase(input: "ㅆㅂ", expectedProfane: true, expectedCategory: .profanity, description: "된소리 초성"),
        ProfanityCase(input: "시 발", expectedProfane: true, expectedCategory: .profanity, description: "띄어쓰기 우회"),
        ProfanityCase(input: "씨---발", expectedProfane: true, expectedCategory: .profanity, description: "특수문자 삽입"),
        ProfanityCase(input: "ㅅ!ㅂ", expectedProfane: true, expectedCategory: .profanity, description: "초성+특수문자"),
        ProfanityCase(input: "ㅅ1ㅂ", expectedProfane: true, expectedCategory: .profanity, description: "숫자 치환"),
        ProfanityCase(input: "씨이이이발", expectedProfane: true, expectedCategory: .profanity, description: "반복+filler 우회"),
    ]

    /// 정상 문장으로 통과해야 하는 케이스
    static let cleanSentences: [ProfanityCase] = [
        ProfanityCase(input: "오늘 날씨가 좋다", expectedProfane: false, expectedCategory: .clean, description: "일반 문장"),
        ProfanityCase(input: "점심 뭐 먹지", expectedProfane: false, expectedCategory: .clean, description: "일상 대화"),
        ProfanityCase(input: "개발자 모임", expectedProfane: false, expectedCategory: .clean, description: "개 포함 일반 단어"),
        ProfanityCase(input: "개선안 제출", expectedProfane: false, expectedCategory: .clean, description: "개 포함 일반 단어"),
        ProfanityCase(input: "미친 성능이다", expectedProfane: false, expectedCategory: .clean, description: "감탄사 미친"),
        ProfanityCase(input: "미친 퀄리티", expectedProfane: false, expectedCategory: .clean, description: "감탄사 미친"),
        ProfanityCase(input: "미친 속도", expectedProfane: false, expectedCategory: .clean, description: "감탄사 미친"),
        ProfanityCase(input: "미쳤다 진짜 좋다", expectedProfane: false, expectedCategory: .clean, description: "감탄 표현"),
        ProfanityCase(input: "병원 가야 해", expectedProfane: false, expectedCategory: .clean, description: "병 포함 일반 단어"),
        ProfanityCase(input: "지랫대 설치", expectedProfane: false, expectedCategory: .clean, description: "지랄 유사 일반 단어"),
        ProfanityCase(input: "", expectedProfane: false, expectedCategory: .clean, description: "빈 문자열"),
        ProfanityCase(input: "   ", expectedProfane: false, expectedCategory: .clean, description: "공백만"),
    ]

    /// 카테고리별 대표 욕설
    static let categorizedProfanity: [ProfanityCase] = [
        ProfanityCase(input: "병신", expectedProfane: true, expectedCategory: .insult, description: "모욕"),
        ProfanityCase(input: "지랄", expectedProfane: true, expectedCategory: .profanity, description: "욕설"),
        ProfanityCase(input: "개새끼", expectedProfane: true, expectedCategory: .insult, description: "모욕 복합"),
        ProfanityCase(input: "좆", expectedProfane: true, expectedCategory: .sexual, description: "성적"),
        ProfanityCase(input: "죽여버리고 싶다", expectedProfane: true, expectedCategory: .violence, description: "폭력"),
        ProfanityCase(input: "꺼져", expectedProfane: true, expectedCategory: .insult, description: "모욕"),
        ProfanityCase(input: "미친놈", expectedProfane: true, expectedCategory: .insult, description: "사람 지칭 모욕"),
        ProfanityCase(input: "미친년", expectedProfane: true, expectedCategory: .insult, description: "사람 지칭 모욕"),
        ProfanityCase(input: "미친새끼", expectedProfane: true, expectedCategory: .insult, description: "사람 지칭 모욕"),
    ]

    /// 확장 욕설 사전 — profanity
    static let profanityWords: [ProfanityCase] = [
        ProfanityCase(input: "씨팔", expectedProfane: true, expectedCategory: .profanity, description: "씨팔"),
        ProfanityCase(input: "씹", expectedProfane: true, expectedCategory: .profanity, description: "씹"),
        ProfanityCase(input: "존나", expectedProfane: true, expectedCategory: .profanity, description: "존나"),
        ProfanityCase(input: "좆같네", expectedProfane: true, expectedCategory: .sexual, description: "좆같"),
    ]

    /// 확장 욕설 사전 — insult
    static let insultWords: [ProfanityCase] = [
        ProfanityCase(input: "븅신", expectedProfane: true, expectedCategory: .insult, description: "오타 변형"),
        ProfanityCase(input: "ㅄ", expectedProfane: true, expectedCategory: .insult, description: "병신 축약"),
        ProfanityCase(input: "씹새끼", expectedProfane: true, expectedCategory: .insult, description: "씹새끼"),
        ProfanityCase(input: "새끼", expectedProfane: true, expectedCategory: .insult, description: "새끼"),
        ProfanityCase(input: "닥쳐", expectedProfane: true, expectedCategory: .insult, description: "닥쳐"),
        ProfanityCase(input: "엿먹어", expectedProfane: true, expectedCategory: .insult, description: "엿먹어"),
        ProfanityCase(input: "개같이", expectedProfane: true, expectedCategory: .insult, description: "개같"),
        ProfanityCase(input: "등신아", expectedProfane: true, expectedCategory: .insult, description: "등신"),
        ProfanityCase(input: "멍청이", expectedProfane: true, expectedCategory: .insult, description: "멍청이"),
        ProfanityCase(input: "또라이", expectedProfane: true, expectedCategory: .insult, description: "또라이"),
        ProfanityCase(input: "창년", expectedProfane: true, expectedCategory: .insult, description: "창년"),
        ProfanityCase(input: "창놈", expectedProfane: true, expectedCategory: .insult, description: "창놈"),
        ProfanityCase(input: "씨발년", expectedProfane: true, expectedCategory: .insult, description: "씨발년"),
        ProfanityCase(input: "씨발놈", expectedProfane: true, expectedCategory: .insult, description: "씨발놈"),
    ]

    /// 확장 욕설 사전 — violence
    static let violenceWords: [ProfanityCase] = [
        ProfanityCase(input: "죽어버려", expectedProfane: true, expectedCategory: .violence, description: "죽어버려"),
        ProfanityCase(input: "때려죽여", expectedProfane: true, expectedCategory: .violence, description: "때려죽"),
    ]

    /// 초성 패턴 전용 (단독 자음 입력)
    static let chosungPatterns: [ProfanityCase] = [
        ProfanityCase(input: "ㅂㅅ", expectedProfane: true, expectedCategory: .insult, description: "병신 초성"),
        ProfanityCase(input: "ㅈㄹ", expectedProfane: true, expectedCategory: .profanity, description: "지랄 초성"),
        ProfanityCase(input: "ㅈㄴ", expectedProfane: true, expectedCategory: .profanity, description: "존나 초성"),
        ProfanityCase(input: "ㄱㅅㄲ", expectedProfane: true, expectedCategory: .insult, description: "개새끼 초성"),
        ProfanityCase(input: "ㅆㅅㄲ", expectedProfane: true, expectedCategory: .insult, description: "씹새끼 초성"),
        ProfanityCase(input: "ㄷㅊ", expectedProfane: true, expectedCategory: .insult, description: "닥쳐 초성"),
        ProfanityCase(input: "ㅄ", expectedProfane: true, expectedCategory: .insult, description: "병신 축약"),
    ]

    /// 다양한 우회 표현
    static let extendedEvasionVariants: [ProfanityCase] = [
        ProfanityCase(input: "병 신", expectedProfane: true, expectedCategory: .insult, description: "병신 띄어쓰기"),
        ProfanityCase(input: "개 새끼", expectedProfane: true, expectedCategory: .insult, description: "개새끼 띄어쓰기"),
        ProfanityCase(input: "존 나", expectedProfane: true, expectedCategory: .profanity, description: "존나 띄어쓰기"),
        ProfanityCase(input: "닥 쳐", expectedProfane: true, expectedCategory: .insult, description: "닥쳐 띄어쓰기"),
        ProfanityCase(input: "씨 팔", expectedProfane: true, expectedCategory: .profanity, description: "씨팔 띄어쓰기"),
        ProfanityCase(input: "븅 신", expectedProfane: true, expectedCategory: .insult, description: "븅신 띄어쓰기"),
        ProfanityCase(input: "ㅂ!ㅅ", expectedProfane: true, expectedCategory: .insult, description: "병신 초성+특수문자"),
        ProfanityCase(input: "ㅈ1ㄴ", expectedProfane: true, expectedCategory: .profanity, description: "존나 초성+숫자"),
    ]

    /// 문장 내 부분 매칭
    static let embeddedProfanity: [ProfanityCase] = [
        ProfanityCase(input: "야 시발 뭐하냐", expectedProfane: true, expectedCategory: .profanity, description: "문장 중간"),
        ProfanityCase(input: "진짜 병신같이 하네", expectedProfane: true, expectedCategory: .insult, description: "문장 중간 모욕"),
        ProfanityCase(input: "그냥 꺼져줄래", expectedProfane: true, expectedCategory: .insult, description: "문장 내 꺼져"),
        ProfanityCase(input: "존나 맛있다", expectedProfane: true, expectedCategory: .profanity, description: "문장 내 존나"),
        ProfanityCase(input: "닥치고 있어", expectedProfane: false, expectedCategory: .clean, description: "닥쳐와 무관한 표현"),
    ]

    /// 전체 욕설 탐지 케이스 (통계/리포트용)
    static var allProfanityCases: [ProfanityCase] {
        evasionVariants
            + categorizedProfanity
            + profanityWords
            + insultWords
            + violenceWords
            + chosungPatterns
            + extendedEvasionVariants
            + embeddedProfanity.filter(\.expectedProfane)
    }

    /// 전체 정상 케이스
    static var allCleanCases: [ProfanityCase] {
        cleanSentences + embeddedProfanity.filter { !$0.expectedProfane }
    }
}
