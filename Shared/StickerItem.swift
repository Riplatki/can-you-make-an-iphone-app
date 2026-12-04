import Foundation

struct StickerStyle: Codable, Hashable {
    let symbol: String
    let caption: String
    let topHex: String
    let bottomHex: String
    let accentHex: String
    let rotationDegrees: Double
}

struct StickerItem: Identifiable, Codable, Hashable {
    let id: String
    var title: String
    var keywords: [String]
    var packName: String
    var isBuiltIn: Bool
    var isFavorite: Bool
    var usageCount: Int
    var lastUsedAt: Date?
    var createdAt: Date

    /// Populated for built-in rendered stickers.
    var style: StickerStyle?
    /// Populated for user-created PNG stickers saved in the shared App Group container.
    var customImageFilename: String?

    var normalizedKeywords: [String] {
        keywords
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            .filter { !$0.isEmpty }
    }
}

struct KeyboardPreferences: Codable, Equatable {
    /// When enabled, tapping a suggested sticker removes the trigger keyword you just typed.
    var replaceKeywordOnTap: Bool = true
    /// Show recent & favorite stickers in the top bar before you start typing.
    var showRecentsWhenEmpty: Bool = true
    /// Subtle haptic feedback on key press and sticker tap.
    var hapticsEnabled: Bool = true
    /// Automatically capitalize the start of sentences.
    var autoCapitalization: Bool = true
}
