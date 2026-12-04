import Combine
import Foundation
import UIKit

enum KeyboardLayoutMode {
    case letters
    case numbers
    case symbols
}

enum ShiftMode {
    case lower
    case upperOnce
    case capsLock

    var isUppercased: Bool {
        self != .lower
    }
}

@MainActor
final class KeyboardControllerModel: ObservableObject {
    @Published var layoutMode: KeyboardLayoutMode = .letters
    @Published var shiftMode: ShiftMode = .upperOnce
    @Published var isDrawerOpen: Bool = false
    @Published var selectedDrawerFilter: String = "All"

    @Published var contextBeforeCursor: String = ""
    @Published var matchResult: StickerMatchResult = StickerMatchResult(activeQuery: "", trailingCharactersToReplace: 0, stickers: [])
    @Published var bannerMessage: String?
    @Published var bannerIsWarning: Bool = false
    @Published var needsInputModeSwitchKey: Bool = true
    @Published var hasFullAccess: Bool = false
    @Published var isDarkAppearance: Bool = false

    let store: StickerStore
    private var lastShiftTapTime: Date = .distantPast
    private var lastSpaceTapTime: Date = .distantPast
    private var bannerDismissTask: Task<Void, Never>?

    // Callbacks wired by KeyboardViewController
    var onInsertText: ((String) -> Void)?
    var onDeleteBackward: ((Int) -> Void)?
    var onAdvanceInputMode: (() -> Void)?
    var onCopyStickerPNG: ((Data) -> Bool)?

    init(store: StickerStore = StickerStore()) {
        self.store = store
        refreshMatches()
    }

    func syncDocumentContext(_ beforeInput: String?, hasFullAccess: Bool, needsGlobe: Bool, isDark: Bool) {
        self.hasFullAccess = hasFullAccess
        self.needsInputModeSwitchKey = needsGlobe
        self.isDarkAppearance = isDark
        self.contextBeforeCursor = beforeInput ?? ""
        updateAutoShift()
        refreshMatches()
    }

    func refreshMatches() {
        matchResult = StickerMatcher.match(
            contextBeforeCursor: contextBeforeCursor,
            in: store.stickers,
            showRecentsWhenEmpty: store.preferences.showRecentsWhenEmpty,
            limit: 12
        )
    }

    func handleCharacterTap(_ rawKey: String) {
        triggerHaptic(.light)
        let output = (layoutMode == .letters && shiftMode.isUppercased) ? rawKey.uppercased() : rawKey
        onInsertText?(output)

        if layoutMode == .letters && shiftMode == .upperOnce {
            shiftMode = .lower
        }
        // Optimistically update local context for zero-latency sticker matching
        contextBeforeCursor.append(output)
        refreshMatches()
    }

    func handleSpaceTap() {
        triggerHaptic(.light)
        let now = Date()
        let doubleTap = now.timeIntervalSince(lastSpaceTapTime) < 0.35
        lastSpaceTapTime = now

        if doubleTap,
           contextBeforeCursor.hasSuffix(" "),
           let prevChar = contextBeforeCursor.dropLast().last,
           prevChar.isLetter || prevChar.isNumber {
            onDeleteBackward?(1)
            onInsertText?(". ")
            contextBeforeCursor.removeLast()
            contextBeforeCursor.append(". ")
            if store.preferences.autoCapitalization {
                shiftMode = .upperOnce
            }
        } else {
            onInsertText?(" ")
            contextBeforeCursor.append(" ")
        }
        refreshMatches()
    }

    func handleReturnTap() {
        triggerHaptic(.light)
        onInsertText?("\n")
        contextBeforeCursor.append("\n")
        if store.preferences.autoCapitalization {
            shiftMode = .upperOnce
        }
        refreshMatches()
    }

    func handleBackspaceTap() {
        triggerHaptic(.light)
        onDeleteBackward?(1)
        if !contextBeforeCursor.isEmpty {
            contextBeforeCursor.removeLast()
        }
        updateAutoShift()
        refreshMatches()
    }

    func handleShiftTap() {
        triggerHaptic(.light)
        let now = Date()
        let isDoubleTap = now.timeIntervalSince(lastShiftTapTime) < 0.32
        lastShiftTapTime = now

        switch shiftMode {
        case .lower:
            shiftMode = .upperOnce
        case .upperOnce:
            shiftMode = isDoubleTap ? .capsLock : .lower
        case .capsLock:
            shiftMode = .lower
        }
    }

    func handleStickerTap(_ sticker: StickerItem) {
        triggerHaptic(.medium)

        guard hasFullAccess else {
            showBanner("Turn on Allow Full Access in Settings to copy stickers", isWarning: true)
            return
        }

        guard let pngData = store.pasteablePNGData(for: sticker) else {
            showBanner("Couldn't render sticker", isWarning: true)
            return
        }

        let copied = onCopyStickerPNG?(pngData) ?? false
        guard copied else {
            showBanner("Clipboard unavailable — check Full Access", isWarning: true)
            return
        }

        // Optionally remove the trigger keyword just typed so the chat stays clean
        if store.preferences.replaceKeywordOnTap && matchResult.trailingCharactersToReplace > 0 {
            let count = matchResult.trailingCharactersToReplace
            onDeleteBackward?(count)
            let dropCount = min(count, contextBeforeCursor.count)
            contextBeforeCursor.removeLast(dropCount)
        }

        store.recordUsage(of: sticker.id)
        refreshMatches()
        showBanner("Copied \(sticker.title) — tap Paste to send", isWarning: false)
    }

    func drawerStickers() -> [StickerItem] {
        switch selectedDrawerFilter {
        case "Favorites":
            return store.favoriteStickers
        case "Recents":
            return store.recentStickers
        default:
            return store.stickers
        }
    }

    private func updateAutoShift() {
        guard layoutMode == .letters, shiftMode != .capsLock else { return }
        guard store.preferences.autoCapitalization else {
            shiftMode = .lower
            return
        }
        let trimmed = contextBeforeCursor.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty {
            shiftMode = .upperOnce
        } else if contextBeforeCursor.hasSuffix("\n") {
            shiftMode = .upperOnce
        } else if contextBeforeCursor.hasSuffix(". ") || contextBeforeCursor.hasSuffix("! ") || contextBeforeCursor.hasSuffix("? ") {
            shiftMode = .upperOnce
        } else {
            shiftMode = .lower
        }
    }

    private func showBanner(_ message: String, isWarning: Bool) {
        bannerDismissTask?.cancel()
        bannerMessage = message
        bannerIsWarning = isWarning
        bannerDismissTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            guard !Task.isCancelled else { return }
            self?.bannerMessage = nil
        }
    }

    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        guard store.preferences.hapticsEnabled else { return }
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
}
