# KorProfanityKit Sample App

입력 문장의 욕설 여부를 실시간으로 보여주는 SwiftUI 샘플 앱입니다.

## 실행 방법

1. `Sample/KorProfanityKitSample.xcodeproj`를 Xcode에서 엽니다.
2. 시뮬레이터 또는 실기기를 선택합니다.
3. Run (⌘R) 합니다.

## 기능

- 입력 시 즉시 `ProfanityFilter.check(_:)` 실행
- iOS 26+에서는 Foundation Models 기반 AI 확인을 기본 사용
- iOS 26 미만이거나 모델을 사용할 수 없으면 룰 엔진으로 fallback
- 욕설 여부, 카테고리, score, confidence, matched terms 표시
- 샘플 문장 버튼으로 빠른 테스트

## 의존성

로컬 Swift Package의 `KorProfanityKit`, `KorProfanityKitFoundationModels` product를 사용합니다.
