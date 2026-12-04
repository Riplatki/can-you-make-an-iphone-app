# Stickey — Inline Keyword Sticker Keyboard for iOS

A native Swift + SwiftUI iPhone app and custom iOS Keyboard Extension that surfaces matching stickers right above your keyboard as you type keywords — just like TikTok's inline sticker suggestions or iOS emoji predictions, without switching to a separate GIF or sticker tab.

## Features

- **Live Keyword Sticker Bar (Keyboard Extension):** As you type keywords or short phrases (like `fire`, `lol`, `no way`, `side eye`, `cat`, `coffee`, `slay`, `bet`), matching stickers slide into the top bar directly above the QWERTY keys.
- **Tap to Copy & Send Anywhere:** Tapping a sticker copies a crisp transparent PNG to the clipboard (ready to paste in iMessage, WhatsApp, Instagram, Telegram, Discord, etc.) and optionally clears the trigger keyword you typed.
- **30+ Built-In Die-Cut Stickers:** Rendered cleanly on-device with bold white sticker borders, gradients, and captions — works completely offline.
- **Custom Photo Sticker Creator (On-Device AI Cutout):** Pick any photo from your library, automatically lift the subject from its background using Apple's on-device Vision framework (`VNGenerateForegroundInstanceMaskRequest`), wrap it in a die-cut white outline, add an optional caption, and assign your own trigger keywords.
- **Interactive Playground:** Test keyword-triggered stickers right inside the main app before switching keyboards.
- **100% On-Device & Private:** All keyword matching and sticker rendering run locally on your iPhone.

## Project Structure

- `Shared/` — Shared models, keyword matcher (`StickerMatcher.swift`), die-cut renderer (`StickerRenderer.swift`), App Group store (`StickerStore.swift`), built-in catalog (`BuiltInStickers.swift`), and Vision subject cutout (`StickerCutoutProcessor.swift`).
- `StickeyApp/` — Companion SwiftUI app (`PlaygroundView`, `StickerLibraryView`, `StickerCreatorView`, `SetupGuideView`).
- `StickeyKeyboard/` — Custom iOS Keyboard Extension (`KeyboardViewController`, `KeyboardRootView`, `KeyboardState`).
- `Stickey.xcodeproj` — Ready-to-open Xcode project (iOS 17+, Swift 5.9). Also includes `project.yml` if you prefer XcodeGen.

## Running in Xcode (on a Mac)

1. Open `Stickey.xcodeproj` in Xcode 15 or newer.
2. Select both the **Stickey** and **StickeyKeyboard** targets under **Signing & Capabilities**:
   - Choose your **Team**.
   - Change the Bundle Identifiers to something unique (e.g., `com.yourname.stickey` and `com.yourname.stickey.keyboard`).
   - Update the **App Groups** capability on **both** targets to match (e.g., `group.com.yourname.stickey`) and update `AppGroupConfig.suiteName` in `Shared/AppGroupConfig.swift` to the same string.
3. Select the **Stickey** scheme and press **Run (⌘R)** on an iPhone or Simulator.
4. To use the keyboard across all iOS apps:
   - Open **Settings → General → Keyboard → Keyboards → Add New Keyboard… → Stickey**.
   - Tap **Stickey** and turn on **Allow Full Access** (required by iOS so the keyboard can copy sticker PNGs to your pasteboard and read custom stickers from the shared App Group).
   - Tap the **Globe (🌐)** key in any app to switch to Stickey and start typing!
