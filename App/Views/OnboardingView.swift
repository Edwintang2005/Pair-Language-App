import SwiftUI

struct OnboardingView: View {
    @Environment(ProgressStore.self) private var progress

    /// With a partner (the default), or on your own.
    @State private var solo = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Pair")
                        .font(.system(size: 48, weight: .bold))
                    Text(solo ? "Learn German or Chinese, five words at a time."
                              : "Teach each other your languages, five words at a time.")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 40)

                VStack(alignment: .leading, spacing: 12) {
                    Text("How are you learning?")
                        .font(.headline)
                    Picker("How are you learning?", selection: $solo.animation(.snappy)) {
                        Text("With a partner").tag(false)
                        Text("On my own").tag(true)
                    }
                    .pickerStyle(.segmented)
                }

                VStack(alignment: .leading, spacing: 16) {
                    if solo {
                        step("1.circle.fill", "Each session gives you five new words, with audio and example sentences.")
                        step("2.circle.fill", "Listen, read the examples, and tap Learned once a word has stuck.")
                        step("3.circle.fill", "Finish the session to add the words to your review.")
                        step("4.circle.fill", "Review and practise your words for a few minutes each day.")
                    } else {
                        step("1.circle.fill", "Each session, you each get five words: yours to learn, and your partner's to teach.")
                        step("2.circle.fill", "Teach your partner their words. The app gives you notes and examples.")
                        step("3.circle.fill", "Tap Taught as you learn each word, then finish the session on both phones.")
                        step("4.circle.fill", "Review your words for a few minutes each day.")
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Which language are you learning?")
                        .font(.headline)
                    ForEach(Language.allCases) { language in
                        Button {
                            progress.choose(learning: language, solo: solo)
                        } label: {
                            HStack {
                                Text(language.flag).font(.largeTitle)
                                VStack(alignment: .leading) {
                                    Text("I'm learning \(language.name)").font(.headline)
                                    Text(solo ? "on my own" : "and teaching \(language.other.name)")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                            }
                            .card()
                        }
                        .buttonStyle(.plain)
                    }
                    Text(solo ? "You can learn with a partner later: switch in Settings."
                              : "Install Pair on both phones. Each of you picks the language you're learning.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(20)
        }
        .background(Color(.systemGroupedBackground))
    }

    private func step(_ symbol: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(.tint)
            Text(text)
        }
    }
}
