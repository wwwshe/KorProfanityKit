import KorProfanityKit
import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ProfanityCheckViewModel()

    private let samples = [
        "ㅅㅂ",
        "ㅄ",
        "ㅅㄲ",
        "ㅂㅅ",
        "ㅁㅊ",
        "ㅈㄹ",
        "ㅈㄴ",
        "ㄱㅅㄲ",
        "씨---발",
        "시     발",
        "오늘 날씨 좋다",
        "미친 성능이다",
        "바보",
        "멍청이",
        "병신",
        "미친놈",
        "개새끼",
        "개 새끼",
        "병 신",
        "미 친 놈",
        "병시이인",
        "미치이인놈",
        "개새끼ㅋㅋ",
        "개!새!끼",
        "병*신",
        "미#친",
        "병신아",
        "개새끼야",
        "미친놈이",
        "바보냐",
        "병신같다",
        "미쳤네",
        "지랄하네",
        "엿먹어",
        "개나리",
        "개구리",
        "개성",
        "병원",
        "신병",
        "미친듯이",
        "지리다",
        "쩐다",
        "대박",
        "레전드"
    ]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    inputSection
                    resultSection
                    sampleSection
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("KorProfanityKit")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("지우기") {
                        viewModel.clear()
                    }
                    .disabled(viewModel.inputText.isEmpty)
                }
            }
        }
    }

    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("입력")
                .font(.headline)

            ZStack(alignment: .topLeading) {
                if viewModel.inputText.isEmpty {
                    Text("문장을 입력하세요")
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 22)
                }

                TextEditor(text: $viewModel.inputText)
                    .frame(minHeight: 120)
                    .padding(8)
            }
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private var resultSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("실시간 판별")
                .font(.headline)

            HStack(spacing: 12) {
                if viewModel.isChecking {
                    ProgressView()
                } else {
                    Image(systemName: viewModel.result.statusSymbol)
                        .font(.title2)
                        .foregroundStyle(viewModel.result.isProfane ? Color.red : Color.green)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.isChecking ? "검사 중" : viewModel.result.statusTitle)
                        .font(.title3.bold())

                    Text(resultSubtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            if !viewModel.inputText.isEmpty && !viewModel.isChecking {
                VStack(spacing: 10) {
                    metricRow(title: "Score", value: String(format: "%.2f", viewModel.result.score))
                    metricRow(title: "Confidence", value: String(format: "%.2f", viewModel.result.confidence))

                    if let reason = viewModel.result.reason {
                        metricRow(title: "Reason", value: reason)
                    }

                    if !viewModel.result.matchedTerms.isEmpty {
                        metricRow(title: "Matched", value: viewModel.result.matchedTerms.joined(separator: ", "))
                    }
                }
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }

    private var resultSubtitle: String {
        if viewModel.inputText.isEmpty {
            return "입력을 기다리는 중"
        }

        if viewModel.isChecking {
            return "AI 판별 결과를 기다리는 중"
        }

        return viewModel.result.category.displayName
    }

    private var sampleSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("샘플 문장")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 8)], spacing: 8) {
                ForEach(samples, id: \.self) { sample in
                    Button(sample) {
                        viewModel.applySample(sample)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
        }
    }

    private func metricRow(title: String, value: String) -> some View {
        HStack(alignment: .top) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .frame(width: 88, alignment: .leading)

            Text(value)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
