import SwiftUI

/// Every word so far, from session 1 up to the current one: yours and (with a partner) theirs.
/// Your own words only appear once you've been taught them, or marked them learned on your own.
struct LibraryView: View {
    let learning: Language

    @Environment(ProgressStore.self) private var progress
    @Environment(ContentLibrary.self) private var content

    @State private var choosingTeaching = false
    @State private var search = ""
    @State private var selected: Word?

    /// Your partner's words. Never on your own, even if you switched while they were showing.
    private var showingTeaching: Bool { choosingTeaching && !progress.isSolo }
    private var language: Language { showingTeaching ? learning.other : learning }

    /// Sessions up to the current one, newest first, each with the words that should be shown.
    private var sections: [(session: Session, words: [Word])] {
        let last = min(progress.currentSession, content.sessionCount)
        return content.sessions
            .filter { $0.number <= last }
            .reversed()
            .map { session in
                let words = content.words(in: session, language: language).filter { word in
                    (showingTeaching || progress.isLearned(word.id) || progress.isTaught(word.id))
                        && word.matches(search)
                }
                return (session, words)
            }
            .filter { !$0.words.isEmpty }
    }

    var body: some View {
        NavigationStack {
            List {
                if !progress.isSolo {
                    Section {
                        Picker("Words", selection: $choosingTeaching) {
                            Text("Learning \(learning.name)").tag(false)
                            Text("Teaching \(learning.other.name)").tag(true)
                        }
                        .pickerStyle(.segmented)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                    }
                }

                ForEach(sections, id: \.session.id) { section in
                    Section {
                        ForEach(section.words) { word in row(word) }
                    } header: {
                        Text("Session \(section.session.number) · \(section.session.theme)")
                    }
                }
            }
            .navigationTitle("Words")
            .searchable(text: $search, prompt: "Search words or meanings")
            .sheet(item: $selected) { word in
                WordDetailView(word: word, isTeaching: showingTeaching)
            }
            .overlay {
                if sections.isEmpty {
                    if !search.isEmpty {
                        ContentUnavailableView.search(text: search)
                    } else {
                        ContentUnavailableView(
                            "No words yet",
                            systemImage: "books.vertical",
                            description: Text(progress.isSolo
                                ? "Your words appear here once you've marked them learned on Today."
                                : "Your words appear here once your partner has taught them.")
                        )
                    }
                }
            }
        }
    }

    private func row(_ word: Word) -> some View {
        Button {
            selected = word
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HeadwordView(word: word, style: .medium)
                    Text(word.gloss)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if progress.data.pinnedWordID == word.id {
                    Image(systemName: "pin.fill")
                        .foregroundStyle(.orange)
                        .accessibilityLabel("Shown on Lock Screen")
                }
                if !showingTeaching, let state = progress.review(for: word.id) {
                    StrengthBadge(strength: Scheduler.strength(of: state))
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
