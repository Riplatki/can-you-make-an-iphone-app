import SwiftUI

private struct DemoMessage: Identifiable {
    let id = UUID()
    let isFromMe: Bool
    let text: String?
    let sticker: StickerItem?
    let timestamp = Date()
}

struct PlaygroundView: View {
    @EnvironmentObject private var store: StickerStore
    @State private var draft = ""
    @State private var messages: [DemoMessage] = [
        DemoMessage(isFromMe: false, text: "Type words like \"fire\", \"lol\", \"no way\", \"cat\", or \"coffee\" below 👇", sticker: nil),
        DemoMessage(isFromMe: false, text: "Matching stickers pop up right above the keyboard — just tap one!", sticker: nil)
    ]

    private let quickKeywords = ["lol", "fire", "no way", "side eye", "cat", "coffee", "slay", "bet"]

    private var matchResult: StickerMatchResult {
        StickerMatcher.match(
            contextBeforeCursor: draft,
            in: store.stickers,
            showRecentsWhenEmpty: true,
            limit: 12
        )
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(messages) { message in
                                messageRow(message)
                                    .id(message.id)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                    }
                    .onChange(of: messages.count) { _, _ in
                        if let lastID = messages.last?.id {
                            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                                proxy.scrollTo(lastID, anchor: .bottom)
                            }
                        }
                    }
                }

                Divider()

                // Quick-try keyword chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Text("Try:")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)

                        ForEach(quickKeywords, id: \.self) { kw in
                            Button {
                                draft = draft.isEmpty ? kw : "\(draft) \(kw)"
                            } label: {
                                Text(kw)
                                    .font(.caption.weight(.medium))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Color.pink.opacity(0.12), in: Capsule())
                                    .foregroundStyle(.pink)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                }
                .background(.ultraThinMaterial)

                // TikTok-style inline sticker suggestion strip
                if !matchResult.stickers.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        if !matchResult.activeQuery.isEmpty {
                            HStack(spacing: 5) {
                                Image(systemName: "sparkle")
                                    .font(.caption2.bold())
                                    .foregroundStyle(.pink)
                                Text("Stickers for \"\(matchResult.activeQuery)\"")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, 14)
                            .padding(.top, 6)
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(matchResult.stickers) { sticker in
                                    Button {
                                        sendSticker(sticker)
                                    } label: {
                                        Image(uiImage: store.thumbnailImage(for: sticker, pixelSize: 160))
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 58, height: 58)
                                            .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                        }
                    }
                    .background(Color(uiColor: .secondarySystemBackground))
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                // Composer bar
                HStack(spacing: 10) {
                    TextField("Type a keyword like \"fire\" or \"lol\"...", text: $draft)
                        .textFieldStyle(.plain)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Color(uiColor: .tertiarySystemBackground), in: Capsule())
                        .submitLabel(.send)
                        .onSubmit(sendDraftText)

                    Button(action: sendDraftText) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.secondary.opacity(0.4) : Color.pink)
                    }
                    .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(.bar)
            }
            .navigationTitle("Stickey Playground")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Clear") {
                        draft = ""
                        messages = Array(messages.prefix(2))
                    }
                    .font(.subheadline)
                }
            }
            .animation(.spring(response: 0.28, dampingFraction: 0.85), value: matchResult.stickers.map(\.id))
        }
    }

    @ViewBuilder
    private func messageRow(_ message: DemoMessage) -> some View {
        HStack {
            if message.isFromMe { Spacer(minLength: 48) }

            if let sticker = message.sticker {
                Image(uiImage: store.thumbnailImage(for: sticker, pixelSize: 280))
                    .resizable()
                    .scaledToFit()
                    .frame(width: 126, height: 126)
            } else if let text = message.text {
                Text(text)
                    .font(.body)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        message.isFromMe ? Color.pink : Color(uiColor: .secondarySystemBackground),
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
                    .foregroundStyle(message.isFromMe ? .white : .primary)
            }

            if !message.isFromMe { Spacer(minLength: 48) }
        }
    }

    private func sendDraftText() {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        messages.append(DemoMessage(isFromMe: true, text: trimmed, sticker: nil))
        draft = ""
    }

    private func sendSticker(_ sticker: StickerItem) {
        if store.preferences.replaceKeywordOnTap && matchResult.trailingCharactersToReplace > 0 {
            let dropCount = min(matchResult.trailingCharactersToReplace, draft.count)
            draft.removeLast(dropCount)
            draft = draft.trimmingCharacters(in: .whitespaces)
            if !draft.isEmpty {
                messages.append(DemoMessage(isFromMe: true, text: draft, sticker: nil))
                draft = ""
            }
        }
        store.recordUsage(of: sticker.id)
        messages.append(DemoMessage(isFromMe: true, text: nil, sticker: sticker))

        if store.preferences.hapticsEnabled {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
    }
}
