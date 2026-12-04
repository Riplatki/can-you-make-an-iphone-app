import Foundation

struct StickerMatchResult: Equatable {
    /// The matched keyword or phrase from the user's current text input (empty if showing recents/defaults).
    let activeQuery: String
    /// Number of characters at the end of `documentContextBeforeInput` that represent the active trigger phrase.
    let trailingCharactersToReplace: Int
    /// Ordered matching stickers (best matches first).
    let stickers: [StickerItem]
}

enum StickerMatcher {
    /// Matches stickers against the text currently before the cursor (e.g. `textDocumentProxy.documentContextBeforeInput`).
    static func match(
        contextBeforeCursor: String,
        in catalog: [StickerItem],
        showRecentsWhenEmpty: Bool = true,
        limit: Int = 12
    ) -> StickerMatchResult {
        let trimmedEnd = trimTrailingPunctuation(from: contextBeforeCursor)
        guard !trimmedEnd.isEmpty else {
            return emptyFallback(catalog: catalog, showRecentsWhenEmpty: showRecentsWhenEmpty, limit: limit)
        }

        // If the user just typed a space, still check the immediately preceding word/2-word phrase
        // so typing "fire " keeps showing fire stickers until they start a new non-matching word.
        let endsWithWhitespace = contextBeforeCursor.last?.isWhitespace == true
        let words = extractRecentWords(from: trimmedEnd, maxWords: 2)
        guard let lastWord = words.last, !lastWord.isEmpty else {
            return emptyFallback(catalog: catalog, showRecentsWhenEmpty: showRecentsWhenEmpty, limit: limit)
        }

        let twoWordPhrase = words.count >= 2 ? "\(words[words.count - 2]) \(lastWord)" : nil

        // Don't trigger on single-character noise unless it's a numeric/exact match (like "w" or "1")
        if lastWord.count < 2 && twoWordPhrase == nil {
            return emptyFallback(catalog: catalog, showRecentsWhenEmpty: showRecentsWhenEmpty, limit: limit)
        }

        // First try 2-word phrase match (e.g. "no way", "good morning", "side eye", "say less", "let's go")
        if let phrase = twoWordPhrase {
            let phraseMatches = scoreStickers(query: phrase, in: catalog, allowPrefix: !endsWithWhitespace, requireMultiWord: true)
            if !phraseMatches.isEmpty {
                let replaceCount = trailingLength(matching: phrase, in: contextBeforeCursor)
                return StickerMatchResult(
                    activeQuery: phrase,
                    trailingCharactersToReplace: replaceCount,
                    stickers: Array(phraseMatches.prefix(limit))
                )
            }
        }

        // Next match the active single word (prefix allowed while actively typing, exact/strong prefix after space)
        let wordMatches = scoreStickers(query: lastWord, in: catalog, allowPrefix: !endsWithWhitespace, requireMultiWord: false)
        if !wordMatches.isEmpty {
            let replaceCount = trailingLength(matching: lastWord, in: contextBeforeCursor)
            return StickerMatchResult(
                activeQuery: lastWord,
                trailingCharactersToReplace: replaceCount,
                stickers: Array(wordMatches.prefix(limit))
            )
        }

        // No match for what they're currently typing -> keep the bar quiet or show subtle recents if user didn't finish a word
        return StickerMatchResult(activeQuery: "", trailingCharactersToReplace: 0, stickers: [])
    }

    /// Full search used inside the Companion App's sticker library.
    static func search(query: String, in catalog: [StickerItem]) -> [StickerItem] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return catalog }

        return catalog
            .compactMap { item -> (StickerItem, Int)? in
                var best = 0
                if item.title.lowercased().contains(q) {
                    best = max(best, item.title.lowercased().hasPrefix(q) ? 85 : 60)
                }
                if item.packName.lowercased().contains(q) {
                    best = max(best, 40)
                }
                for kw in item.normalizedKeywords {
                    if kw == q {
                        best = max(best, 120)
                    } else if kw.hasPrefix(q) {
                        best = max(best, 95)
                    } else if kw.contains(q) {
                        best = max(best, 65)
                    }
                }
                return best > 0 ? (item, best) : nil
            }
            .sorted { lhs, rhs in
                if lhs.1 != rhs.1 { return lhs.1 > rhs.1 }
                return lhs.0.usageCount > rhs.0.usageCount
            }
            .map(\.0)
    }

    // MARK: - Private Helpers

    private static func scoreStickers(
        query: String,
        in catalog: [StickerItem],
        allowPrefix: Bool,
        requireMultiWord: Bool
    ) -> [StickerItem] {
        let q = query.lowercased()
        let scored: [(StickerItem, Int)] = catalog.compactMap { item in
            var bestScore = 0
            for kw in item.normalizedKeywords {
                if requireMultiWord && !kw.contains(" ") { continue }

                if kw == q {
                    bestScore = max(bestScore, 140)
                } else if allowPrefix && q.count >= 2 && kw.hasPrefix(q) {
                    // Prefer tighter prefix matches ("fir" -> "fire" beats "fireplace")
                    let tightness = max(0, 20 - (kw.count - q.count))
                    bestScore = max(bestScore, 90 + tightness)
                } else if !requireMultiWord && q.count >= 4 && kw.contains(q) {
                    bestScore = max(bestScore, 55)
                }
            }

            guard bestScore > 0 else { return nil }

            // Boost user's custom stickers, favorites, and frequently used stickers
            var total = bestScore
            if !item.isBuiltIn { total += 15 }
            if item.isFavorite { total += 10 }
            total += min(item.usageCount * 2, 20)
            return (item, total)
        }

        return scored
            .sorted { lhs, rhs in
                if lhs.1 != rhs.1 { return lhs.1 > rhs.1 }
                let lDate = lhs.0.lastUsedAt ?? .distantPast
                let rDate = rhs.0.lastUsedAt ?? .distantPast
                if lDate != rDate { return lDate > rDate }
                return lhs.0.title < rhs.0.title
            }
            .map(\.0)
    }

    private static func emptyFallback(
        catalog: [StickerItem],
        showRecentsWhenEmpty: Bool,
        limit: Int
    ) -> StickerMatchResult {
        guard showRecentsWhenEmpty else {
            return StickerMatchResult(activeQuery: "", trailingCharactersToReplace: 0, stickers: [])
        }
        let ordered = catalog.sorted { lhs, rhs in
            if lhs.isFavorite != rhs.isFavorite { return lhs.isFavorite }
            let lUsed = lhs.lastUsedAt ?? .distantPast
            let rUsed = rhs.lastUsedAt ?? .distantPast
            if lUsed != rUsed { return lUsed > rUsed }
            if lhs.usageCount != rhs.usageCount { return lhs.usageCount > rhs.usageCount }
            if lhs.isBuiltIn != rhs.isBuiltIn { return !lhs.isBuiltIn }
            return lhs.title < rhs.title
        }
        return StickerMatchResult(
            activeQuery: "",
            trailingCharactersToReplace: 0,
            stickers: Array(ordered.prefix(limit))
        )
    }

    private static func trimTrailingPunctuation(from text: String) -> String {
        var result = text
        while let last = result.last, last.isWhitespace || last.isPunctuation {
            result.removeLast()
        }
        return result
    }

    private static func extractRecentWords(from text: String, maxWords: Int) -> [String] {
        // Split on whitespace and sentence breaks, keep apostrophes inside words like "let's" or "i'm"
        let separators = CharacterSet.whitespacesAndNewlines.union(.init(charactersIn: ",.!?;:()[]{}\"/"))
        let tokens = text
            .lowercased()
            .components(separatedBy: separators)
            .filter { !$0.isEmpty }
        return Array(tokens.suffix(maxWords))
    }

    private static func trailingLength(matching phrase: String, in rawContext: String) -> Int {
        let lowerRaw = rawContext.lowercased()
        if let range = lowerRaw.range(of: phrase, options: .backwards) {
            return lowerRaw.distance(from: range.lowerBound, to: lowerRaw.endIndex)
        }
        return 0
    }
}
