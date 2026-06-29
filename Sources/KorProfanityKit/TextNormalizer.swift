import Foundation

/// 한국어 욕설 우회 표현을 정규화합니다.
public struct TextNormalizer: Sendable {
    public init() {}

    public func normalize(_ text: String) -> String {
        var result = text.lowercased()

        result = collapseWhitespace(result)
        result = removeSpecialCharacters(result)
        result = collapseRepeatedCharacters(result)
        result = normalizeNumberSubstitutions(result)
        result = removeInsertedFillerSyllables(result)

        return result
    }

    /// 사전·초성 매칭에 사용하는 압축 형태를 반환합니다.
    public func compact(_ text: String) -> String {
        normalize(text).replacingOccurrences(of: " ", with: "")
    }

    /// 텍스트에서 한글 초성을 추출합니다.
    public func extractChosung(_ text: String) -> String {
        let compactText = compact(text)
        var chosung = ""

        for scalar in compactText.unicodeScalars {
            guard let chosungChar = Self.chosung(from: scalar) else { continue }
            chosung.append(chosungChar)
        }

        return chosung
    }

    /// 사용자가 직접 입력한 단독 자음만 추출합니다 (예: "ㅅㅂ").
    ///
    /// ``extractChosung(_:)``와 달리 완성형 음절에서 초성을 뽑지 않으므로
    /// "미친"이 "ㅁㅊ"으로 줄어들지 않습니다.
    public func extractStandaloneJamo(_ text: String) -> String {
        let compactText = compact(text)
        var jamo = ""

        for scalar in compactText.unicodeScalars where (0x3131...0x314E).contains(scalar.value) {
            jamo.append(Character(scalar))
        }

        return jamo
    }

    private func collapseWhitespace(_ text: String) -> String {
        text
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    private func removeSpecialCharacters(_ text: String) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: " ")
        allowed.insert(charactersIn: Unicode.Scalar(0xAC00)!...Unicode.Scalar(0xD7A3)!)
        allowed.insert(charactersIn: Unicode.Scalar(0x3131)!...Unicode.Scalar(0x314E)!)
        allowed.insert(charactersIn: Unicode.Scalar(0x314F)!...Unicode.Scalar(0x3163)!)

        return String(text.unicodeScalars.filter { allowed.contains($0) })
    }

    private func collapseRepeatedCharacters(_ text: String) -> String {
        guard !text.isEmpty else { return text }

        var result = ""
        var previous: Character?

        for character in text {
            if character == previous { continue }
            result.append(character)
            previous = character
        }

        return result
    }

    private func normalizeNumberSubstitutions(_ text: String) -> String {
        var result = text
        let substitutions: [Character: Character] = [
            "0": "o",
            "1": "i",
            "3": "e",
            "4": "a",
            "5": "s",
            "7": "t",
            "8": "b",
        ]

        for (number, letter) in substitutions {
            result = result.replacingOccurrences(of: String(number), with: String(letter))
        }

        return result
    }

    /// 욕설 필터 우회에 흔히 삽입되는 filler 음절을 제거합니다.
    private func removeInsertedFillerSyllables(_ text: String) -> String {
        text.replacingOccurrences(of: "이", with: "")
    }

    private static let chosungList: [Character] = [
        "ㄱ", "ㄲ", "ㄴ", "ㄷ", "ㄸ", "ㄹ", "ㅁ", "ㅂ", "ㅃ",
        "ㅅ", "ㅆ", "ㅇ", "ㅈ", "ㅉ", "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ",
    ]

    private static func chosung(from scalar: Unicode.Scalar) -> Character? {
        let value = scalar.value

        if (0x3131...0x314E).contains(value) {
            return Character(scalar)
        }

        guard (0xAC00...0xD7A3).contains(value) else { return nil }

        let index = Int((value - 0xAC00) / 28 / 21)
        guard chosungList.indices.contains(index) else { return nil }
        return chosungList[index]
    }
}
