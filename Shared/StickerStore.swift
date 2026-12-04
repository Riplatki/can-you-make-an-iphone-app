import Combine
import Foundation
import UIKit

@MainActor
final class StickerStore: ObservableObject {
    @Published private(set) var stickers: [StickerItem] = []
    @Published var preferences: KeyboardPreferences = KeyboardPreferences() {
        didSet { savePreferences() }
    }

    private let imageCache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        // Keep memory footprint conservative so the keyboard extension stays well under iOS's ~60 MB limit.
        cache.countLimit = 48
        cache.totalCostLimit = 12 * 1024 * 1024
        return cache
    }()

    private let catalogFilename = "stickey_catalog_v1.json"
    private let preferencesKey = "stickey_keyboard_preferences_v1"
    private let imagesFolderName = "CustomStickers"

    init() {
        loadPreferences()
        loadCatalog()
    }

    // MARK: - Reload (useful when switching between App and Keyboard Extension)

    func reloadFromDisk() {
        loadPreferences()
        loadCatalog()
    }

    // MARK: - Queries

    var packs: [String] {
        let names = Set(stickers.map(\.packName))
        let preferredOrder = ["My Stickers", "Reactions", "Replies", "Love & Cute", "Daily Vibes"]
        return names.sorted { lhs, rhs in
            let li = preferredOrder.firstIndex(of: lhs) ?? Int.max
            let ri = preferredOrder.firstIndex(of: rhs) ?? Int.max
            if li != ri { return li < ri }
            return lhs < rhs
        }
    }

    var favoriteStickers: [StickerItem] {
        stickers.filter(\.isFavorite)
    }

    var recentStickers: [StickerItem] {
        stickers
            .filter { $0.usageCount > 0 || $0.lastUsedAt != nil }
            .sorted { ($0.lastUsedAt ?? .distantPast) > ($1.lastUsedAt ?? .distantPast) }
    }

    // MARK: - Image Retrieval

    func thumbnailImage(for sticker: StickerItem, pixelSize: CGFloat = 160) -> UIImage {
        let cacheKey = "\(sticker.id)_\(Int(pixelSize))" as NSString
        if let cached = imageCache.object(forKey: cacheKey) {
            return cached
        }

        let image: UIImage
        if let filename = sticker.customImageFilename,
           let loaded = loadCustomImage(filename: filename, maxPixelSize: pixelSize) {
            image = loaded
        } else if let style = sticker.style {
            image = StickerRenderer.renderBuiltIn(style: style, pixelSize: pixelSize)
        } else {
            image = UIImage(systemName: "face.smiling") ?? UIImage()
        }

        let cost = Int(image.size.width * image.size.height * 4)
        imageCache.setObject(image, forKey: cacheKey, cost: cost)
        return image
    }

    /// Returns crisp PNG data (384x384) suitable for pasting into iMessage, WhatsApp, Instagram, etc.
    func pasteablePNGData(for sticker: StickerItem) -> Data? {
        if let filename = sticker.customImageFilename {
            let fileURL = customImagesDirectory.appendingPathComponent(filename)
            if let data = try? Data(contentsOf: fileURL) {
                return data
            }
        }
        if let style = sticker.style {
            let rendered = StickerRenderer.renderBuiltIn(style: style, pixelSize: 384)
            return rendered.pngData()
        }
        return nil
    }

    // MARK: - Mutations

    func recordUsage(of stickerID: String) {
        guard let index = stickers.firstIndex(where: { $0.id == stickerID }) else { return }
        stickers[index].usageCount += 1
        stickers[index].lastUsedAt = Date()
        saveCatalog()
    }

    func toggleFavorite(stickerID: String) {
        guard let index = stickers.firstIndex(where: { $0.id == stickerID }) else { return }
        stickers[index].isFavorite.toggle()
        saveCatalog()
    }

    func updateKeywords(for stickerID: String, title: String, keywords: [String]) {
        guard let index = stickers.firstIndex(where: { $0.id == stickerID }) else { return }
        stickers[index].title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        stickers[index].keywords = keywords
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            .filter { !$0.isEmpty }
        saveCatalog()
    }

    @discardableResult
    func addCustomSticker(
        title: String,
        keywords: [String],
        packName: String = "My Stickers",
        image: UIImage
    ) -> StickerItem? {
        let id = "custom-\(UUID().uuidString)"
        let filename = "\(id).png"

        guard let pngData = image.pngData() else { return nil }
        ensureCustomImagesDirectory()
        let destination = customImagesDirectory.appendingPathComponent(filename)

        do {
            try pngData.write(to: destination, options: [.atomic])
        } catch {
            return nil
        }

        let cleanedKeywords = keywords
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            .filter { !$0.isEmpty }

        let item = StickerItem(
            id: id,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Custom Sticker" : title,
            keywords: cleanedKeywords.isEmpty ? [title.lowercased()] : cleanedKeywords,
            packName: packName,
            isBuiltIn: false,
            isFavorite: true,
            usageCount: 0,
            lastUsedAt: nil,
            createdAt: Date(),
            style: nil,
            customImageFilename: filename
        )

        stickers.insert(item, at: 0)
        saveCatalog()
        return item
    }

    func deleteSticker(stickerID: String) {
        guard let index = stickers.firstIndex(where: { $0.id == stickerID }) else { return }
        let removed = stickers.remove(at: index)
        if let filename = removed.customImageFilename {
            let fileURL = customImagesDirectory.appendingPathComponent(filename)
            try? FileManager.default.removeItem(at: fileURL)
        }
        saveCatalog()
    }

    func resetBuiltInStickers() {
        let customOnly = stickers.filter { !$0.isBuiltIn }
        stickers = customOnly + BuiltInStickers.all
        saveCatalog()
    }

    // MARK: - Persistence

    private var catalogFileURL: URL {
        AppGroupConfig.sharedContainerURL.appendingPathComponent(catalogFilename)
    }

    private var customImagesDirectory: URL {
        AppGroupConfig.sharedContainerURL.appendingPathComponent(imagesFolderName, isDirectory: true)
    }

    private func ensureCustomImagesDirectory() {
        let fm = FileManager.default
        if !fm.fileExists(atPath: customImagesDirectory.path) {
            try? fm.createDirectory(at: customImagesDirectory, withIntermediateDirectories: true)
        }
    }

    private func loadCustomImage(filename: String, maxPixelSize: CGFloat) -> UIImage? {
        let url = customImagesDirectory.appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: url),
              let fullImage = UIImage(data: data) else {
            return nil
        }
        guard max(fullImage.size.width, fullImage.size.height) > maxPixelSize else {
            return fullImage
        }
        let scale = maxPixelSize / max(fullImage.size.width, fullImage.size.height)
        let targetSize = CGSize(width: fullImage.size.width * scale, height: fullImage.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = false
        return UIGraphicsImageRenderer(size: targetSize, format: format).image { _ in
            fullImage.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }

    private func loadCatalog() {
        if let data = try? Data(contentsOf: catalogFileURL),
           let decoded = try? JSONDecoder().decode([StickerItem].self, from: data),
           !decoded.isEmpty {
            // Merge any newly added built-in stickers while preserving user edits & usage stats
            let existingIDs = Set(decoded.map(\.id))
            let missingBuiltIns = BuiltInStickers.all.filter { !existingIDs.contains($0.id) }
            self.stickers = decoded + missingBuiltIns
            if !missingBuiltIns.isEmpty {
                saveCatalog()
            }
        } else {
            self.stickers = BuiltInStickers.all
            saveCatalog()
        }
    }

    private func saveCatalog() {
        guard let data = try? JSONEncoder().encode(stickers) else { return }
        try? data.write(to: catalogFileURL, options: [.atomic])
    }

    private func loadPreferences() {
        let defaults = AppGroupConfig.sharedDefaults
        if let data = defaults.data(forKey: preferencesKey),
           let decoded = try? JSONDecoder().decode(KeyboardPreferences.self, from: data) {
            self.preferences = decoded
        }
    }

    private func savePreferences() {
        guard let data = try? JSONEncoder().encode(preferences) else { return }
        AppGroupConfig.sharedDefaults.set(data, forKey: preferencesKey)
    }
}
