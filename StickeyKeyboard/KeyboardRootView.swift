import SwiftUI

struct KeyboardRootView: View {
    @ObservedObject var model: KeyboardControllerModel

    private let letterRow1 = ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"]
    private let letterRow2 = ["a", "s", "d", "f", "g", "h", "j", "k", "l"]
    private let letterRow3 = ["z", "x", "c", "v", "b", "n", "m"]

    private let numberRow1 = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]
    private let numberRow2 = ["-", "/", ":", ";", "(", ")", "$", "&", "@", "\""]
    private let numberRow3 = [".", ",", "?", "!", "'"]

    private let symbolRow1 = ["[", "]", "{", "}", "#", "%", "^", "*", "+", "="]
    private let symbolRow2 = ["_", "\\", "|", "~", "<", ">", "€", "£", "¥", "•"]
    private let symbolRow3 = [".", ",", "?", "!", "'"]

    private var keyboardBackground: Color {
        model.isDarkAppearance
            ? Color(red: 0.11, green: 0.11, blue: 0.12)
            : Color(red: 0.82, green: 0.84, blue: 0.86)
    }

    private var keyFill: Color {
        model.isDarkAppearance
            ? Color(red: 0.34, green: 0.34, blue: 0.36)
            : Color.white
    }

    private var specialKeyFill: Color {
        model.isDarkAppearance
            ? Color(red: 0.22, green: 0.22, blue: 0.24)
            : Color(red: 0.68, green: 0.70, blue: 0.74)
    }

    private var keyText: Color {
        model.isDarkAppearance ? .white : .black
    }

    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Inline TikTok-Style Sticker Suggestion Strip (Always Visible Above Keys)
            stickerSuggestionBar
                .frame(height: 56)

            // MARK: - Main Area: Either Normal Keyboard Keys or Quick Sticker Drawer
            if model.isDrawerOpen {
                inlineStickerDrawer
                    .frame(height: 222)
            } else {
                keyRows
                    .frame(height: 222)
            }
        }
        .background(keyboardBackground)
    }

    // MARK: - Top Sticker Suggestion Strip

    private var stickerSuggestionBar: some View {
        ZStack {
            HStack(spacing: 6) {
                // Toggle inline sticker browser button
                Button {
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.84)) {
                        model.isDrawerOpen.toggle()
                    }
                } label: {
                    Image(systemName: model.isDrawerOpen ? "keyboard" : "face.smiling.inverse")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(model.isDrawerOpen ? .white : .pink)
                        .frame(width: 38, height: 38)
                        .background(
                            model.isDrawerOpen ? Color.pink : keyFill.opacity(0.85),
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                        )
                }
                .buttonStyle(.plain)
                .padding(.leading, 6)

                if let banner = model.bannerMessage {
                    // Status / Copied pill
                    HStack(spacing: 6) {
                        Image(systemName: model.bannerIsWarning ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                            .font(.caption.bold())
                        Text(banner)
                            .font(.caption.weight(.semibold))
                            .lineLimit(1)
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(
                        model.bannerIsWarning ? Color.orange : Color.pink,
                        in: Capsule()
                    )
                    .padding(.trailing, 8)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                } else if model.matchResult.stickers.isEmpty {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkle")
                            .font(.caption)
                            .foregroundStyle(.pink)
                        Text("Type keywords like \"fire\", \"lol\", \"cat\" for stickers")
                            .font(.caption)
                            .foregroundStyle(keyText.opacity(0.55))
                            .lineLimit(1)
                        Spacer()
                    }
                    .padding(.horizontal, 6)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            if !model.matchResult.activeQuery.isEmpty {
                                Text(model.matchResult.activeQuery)
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(.pink)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.pink.opacity(0.14), in: Capsule())
                            }

                            ForEach(model.matchResult.stickers) { sticker in
                                Button {
                                    model.handleStickerTap(sticker)
                                } label: {
                                    Image(uiImage: model.store.thumbnailImage(for: sticker, pixelSize: 132))
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 46, height: 46)
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                }
            }
        }
        .background(model.isDarkAppearance ? Color.black.opacity(0.22) : Color.white.opacity(0.35))
        .animation(.easeInOut(duration: 0.16), value: model.bannerMessage)
        .animation(.spring(response: 0.24, dampingFraction: 0.86), value: model.matchResult.stickers.map(\.id))
    }

    // MARK: - Inline Sticker Drawer (Optional Quick Browse)

    private var inlineStickerDrawer: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                ForEach(["All", "Favorites", "Recents"], id: \.self) { filter in
                    Button {
                        model.selectedDrawerFilter = filter
                    } label: {
                        Text(filter)
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(
                                model.selectedDrawerFilter == filter ? Color.pink : specialKeyFill,
                                in: Capsule()
                            )
                            .foregroundStyle(model.selectedDrawerFilter == filter ? .white : keyText)
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .padding(.horizontal, 10)
            .padding(.top, 6)

            let items = model.drawerStickers()
            if items.isEmpty {
                Spacer()
                Text("No stickers in \(model.selectedDrawerFilter) yet")
                    .font(.caption)
                    .foregroundStyle(keyText.opacity(0.6))
                Spacer()
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 64), spacing: 8)], spacing: 8) {
                        ForEach(items) { sticker in
                            Button {
                                model.handleStickerTap(sticker)
                            } label: {
                                Image(uiImage: model.store.thumbnailImage(for: sticker, pixelSize: 144))
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 62, height: 62)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.bottom, 8)
                }
            }
        }
    }

    // MARK: - Keyboard Rows

    private var keyRows: some View {
        VStack(spacing: 10) {
            switch model.layoutMode {
            case .letters:
                rowView(letterRow1, uppercase: model.shiftMode.isUppercased)
                rowView(letterRow2, uppercase: model.shiftMode.isUppercased)
                    .padding(.horizontal, 16)
                letterBottomAlphaRow
            case .numbers:
                rowView(numberRow1, uppercase: false)
                rowView(numberRow2, uppercase: false)
                symbolBottomRow(keys: numberRow3, toggleLabel: "#+=", targetMode: .symbols)
            case .symbols:
                rowView(symbolRow1, uppercase: false)
                rowView(symbolRow2, uppercase: false)
                symbolBottomRow(keys: symbolRow3, toggleLabel: "123", targetMode: .numbers)
            }

            bottomControlRow
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 8)
    }

    private func rowView(_ keys: [String], uppercase: Bool) -> some View {
        HStack(spacing: 6) {
            ForEach(keys, id: \.self) { key in
                let display = uppercase ? key.uppercased() : key
                Button {
                    model.handleCharacterTap(key)
                } label: {
                    Text(display)
                        .font(.system(size: 22, weight: .regular))
                        .foregroundStyle(keyText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                        .background(keyFill, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .shadow(color: .black.opacity(0.22), radius: 0.5, x: 0, y: 1)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var letterBottomAlphaRow: some View {
        HStack(spacing: 6) {
            // Shift key
            Button {
                model.handleShiftTap()
            } label: {
                Image(systemName: shiftSymbolName)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(model.shiftMode.isUppercased ? (model.isDarkAppearance ? .black : .black) : keyText)
                    .frame(width: 44, height: 42)
                    .background(
                        model.shiftMode.isUppercased ? Color.white : specialKeyFill,
                        in: RoundedRectangle(cornerRadius: 6, style: .continuous)
                    )
                    .shadow(color: .black.opacity(0.22), radius: 0.5, x: 0, y: 1)
            }
            .buttonStyle(.plain)

            HStack(spacing: 6) {
                ForEach(letterRow3, id: \.self) { key in
                    let display = model.shiftMode.isUppercased ? key.uppercased() : key
                    Button {
                        model.handleCharacterTap(key)
                    } label: {
                        Text(display)
                            .font(.system(size: 22, weight: .regular))
                            .foregroundStyle(keyText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 42)
                            .background(keyFill, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .shadow(color: .black.opacity(0.22), radius: 0.5, x: 0, y: 1)
                    }
                    .buttonStyle(.plain)
                }
            }

            BackspaceKeyButton(
                fill: specialKeyFill,
                foreground: keyText,
                onDelete: { model.handleBackspaceTap() }
            )
            .frame(width: 44, height: 42)
        }
    }

    private func symbolBottomRow(keys: [String], toggleLabel: String, targetMode: KeyboardLayoutMode) -> some View {
        HStack(spacing: 6) {
            Button {
                model.layoutMode = targetMode
            } label: {
                Text(toggleLabel)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(keyText)
                    .frame(width: 46, height: 42)
                    .background(specialKeyFill, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .shadow(color: .black.opacity(0.22), radius: 0.5, x: 0, y: 1)
            }
            .buttonStyle(.plain)

            HStack(spacing: 6) {
                ForEach(keys, id: \.self) { key in
                    Button {
                        model.handleCharacterTap(key)
                    } label: {
                        Text(key)
                            .font(.system(size: 22, weight: .regular))
                            .foregroundStyle(keyText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 42)
                            .background(keyFill, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .shadow(color: .black.opacity(0.22), radius: 0.5, x: 0, y: 1)
                    }
                    .buttonStyle(.plain)
                }
            }

            BackspaceKeyButton(
                fill: specialKeyFill,
                foreground: keyText,
                onDelete: { model.handleBackspaceTap() }
            )
            .frame(width: 46, height: 42)
        }
    }

    private var bottomControlRow: some View {
        HStack(spacing: 6) {
            // 123 / ABC mode toggle
            Button {
                model.layoutMode = (model.layoutMode == .letters) ? .numbers : .letters
            } label: {
                Text(model.layoutMode == .letters ? "123" : "ABC")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(keyText)
                    .frame(width: 46, height: 42)
                    .background(specialKeyFill, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .shadow(color: .black.opacity(0.22), radius: 0.5, x: 0, y: 1)
            }
            .buttonStyle(.plain)

            // Globe / Next Keyboard button (when iOS requires it)
            if model.needsInputModeSwitchKey {
                Button {
                    model.onAdvanceInputMode?()
                } label: {
                    Image(systemName: "globe")
                        .font(.system(size: 19, weight: .regular))
                        .foregroundStyle(keyText)
                        .frame(width: 42, height: 42)
                        .background(specialKeyFill, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .shadow(color: .black.opacity(0.22), radius: 0.5, x: 0, y: 1)
                }
                .buttonStyle(.plain)
            }

            // Spacebar
            Button {
                model.handleSpaceTap()
            } label: {
                Text("space")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(keyText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 42)
                    .background(keyFill, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .shadow(color: .black.opacity(0.22), radius: 0.5, x: 0, y: 1)
            }
            .buttonStyle(.plain)

            // Return key
            Button {
                model.handleReturnTap()
            } label: {
                Text("return")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(keyText)
                    .frame(width: 82, height: 42)
                    .background(specialKeyFill, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .shadow(color: .black.opacity(0.22), radius: 0.5, x: 0, y: 1)
            }
            .buttonStyle(.plain)
        }
    }

    private var shiftSymbolName: String {
        switch model.shiftMode {
        case .lower: return "shift"
        case .upperOnce: return "shift.fill"
        case .capsLock: return "capslock.fill"
        }
    }
}

/// Supports both single-tap delete and press-and-hold continuous backspace.
private struct BackspaceKeyButton: View {
    let fill: Color
    let foreground: Color
    let onDelete: () -> Void

    @State private var repeatTask: Task<Void, Never>?
    @State private var isPressed = false

    var body: some View {
        Image(systemName: "delete.left")
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(isPressed ? fill.opacity(0.7) : fill, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .shadow(color: .black.opacity(0.22), radius: 0.5, x: 0, y: 1)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        guard !isPressed else { return }
                        isPressed = true
                        onDelete()
                        repeatTask = Task {
                            try? await Task.sleep(nanoseconds: 420_000_000)
                            while !Task.isCancelled {
                                await MainActor.run { onDelete() }
                                try? await Task.sleep(nanoseconds: 85_000_000)
                            }
                        }
                    }
                    .onEnded { _ in
                        isPressed = false
                        repeatTask?.cancel()
                        repeatTask = nil
                    }
            )
    }
}
