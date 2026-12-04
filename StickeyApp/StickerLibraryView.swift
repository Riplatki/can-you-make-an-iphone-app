import SwiftUI
import UniformTypeIdentifiers

struct StickerLibraryView: View {
    @EnvironmentObject private var store: StickerStore
    var onRequestCreate: () -> Void

    @State private var searchText = ""
    @State private var selectedPack = "All"
    @State private var editingSticker: StickerItem?
    @State private var copiedToast: String?

    private var packFilters: [String] {
        ["All", "Favorites"] + store.packs
    }

    private var filteredStickers: [StickerItem] {
        let base: [StickerItem]
        switch selectedPack {
        case "All":
            base = store.stickers
        case "Favorites":
            base = store.favoriteStickers
        default:
            base = store.stickers.filter { $0.packName == selectedPack }
        }
        return StickerMatcher.search(query: searchText, in: base)
    }

    private let columns = [
        GridItem(.adaptive(minimum: 100), spacing: 14)
    ]

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        // Pack filter pills
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(packFilters, id: \.self) { pack in
                                    Button {
                                        withAnimation(.easeInOut(duration: 0.18)) {
                                            selectedPack = pack
                                        }
                                    } label: {
                                        Text(pack)
                                            .font(.subheadline.weight(.semibold))
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 7)
                                            .background(
                                                selectedPack == pack
                                                    ? Color.pink
                                                    : Color(uiColor: .secondarySystemBackground),
                                                in: Capsule()
                                            )
                                            .foregroundStyle(selectedPack == pack ? .white : .primary)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 16)
                        }

                        if filteredStickers.isEmpty {
                            ContentUnavailableView(
                                "No Stickers Found",
                                systemImage: "face.smiling",
                                description: Text("Try another keyword or create a custom sticker from your photos.")
                            )
                            .padding(.top, 48)
                        } else {
                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(filteredStickers) { sticker in
                                    stickerCard(sticker)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 32)
                        }
                    }
                    .padding(.top, 6)
                }

                if let toast = copiedToast {
                    Text(toast)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(.black.opacity(0.84), in: Capsule())
                        .padding(.bottom, 16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("Stickers")
            .searchable(text: $searchText, prompt: "Search by keyword (e.g. fire, lol)")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onRequestCreate) {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                }
            }
            .sheet(item: $editingSticker) { sticker in
                StickerEditorSheet(sticker: sticker)
            }
        }
    }

    private func stickerCard(_ sticker: StickerItem) -> some View {
        VStack(spacing: 6) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color(uiColor: .secondarySystemBackground))
                    .aspectRatio(1, contentMode: .fit)
                    .overlay {
                        Image(uiImage: store.thumbnailImage(for: sticker, pixelSize: 200))
                            .resizable()
                            .scaledToFit()
                            .padding(10)
                    }

                Button {
                    store.toggleFavorite(stickerID: sticker.id)
                } label: {
                    Image(systemName: sticker.isFavorite ? "heart.fill" : "heart")
                        .font(.caption.bold())
                        .foregroundStyle(sticker.isFavorite ? .pink : .secondary)
                        .padding(7)
                        .background(.ultraThinMaterial, in: Circle())
                }
                .padding(6)
            }
            .onTapGesture {
                editingSticker = sticker
            }
            .contextMenu {
                Button {
                    copySticker(sticker)
                } label: {
                    Label("Copy Sticker PNG", systemImage: "doc.on.doc")
                }

                Button {
                    editingSticker = sticker
                } label: {
                    Label("Edit Trigger Keywords", systemImage: "tag")
                }

                Button {
                    store.toggleFavorite(stickerID: sticker.id)
                } label: {
                    Label(sticker.isFavorite ? "Remove Favorite" : "Favorite", systemImage: sticker.isFavorite ? "heart.slash" : "heart")
                }

                if !sticker.isBuiltIn {
                    Button(role: .destructive) {
                        store.deleteSticker(stickerID: sticker.id)
                    } label: {
                        Label("Delete Sticker", systemImage: "trash")
                    }
                }
            }

            Text(sticker.title)
                .font(.caption.weight(.semibold))
                .lineLimit(1)

            Text(sticker.keywords.prefix(3).joined(separator: ", "))
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }

    private func copySticker(_ sticker: StickerItem) {
        if let png = store.pasteablePNGData(for: sticker) {
            UIPasteboard.general.setData(png, forPasteboardType: UTType.png.identifier)
            store.recordUsage(of: sticker.id)
            withAnimation { copiedToast = "Copied \"\(sticker.title)\" — paste in any chat" }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation { copiedToast = nil }
            }
        }
    }
}

private struct StickerEditorSheet: View {
    @EnvironmentObject private var store: StickerStore
    @Environment(\.dismiss) private var dismiss

    let sticker: StickerItem
    @State private var title: String
    @State private var keywordsText: String

    init(sticker: StickerItem) {
        self.sticker = sticker
        _title = State(initialValue: sticker.title)
        _keywordsText = State(initialValue: sticker.keywords.joined(separator: ", "))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        Image(uiImage: store.thumbnailImage(for: sticker, pixelSize: 280))
                            .resizable()
                            .scaledToFit()
                            .frame(width: 150, height: 150)
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }

                Section("Details") {
                    TextField("Sticker Name", text: $title)
                }

                Section {
                    TextField("lol, fire, dead, funny", text: $keywordsText, axis: .vertical)
                        .lineLimit(2...5)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                } header: {
                    Text("Trigger Keywords")
                } footer: {
                    Text("Separate keywords or short phrases with commas. Typing any of these on the Stickey keyboard pops this sticker up automatically.")
                }

                if !sticker.isBuiltIn {
                    Section {
                        Button(role: .destructive) {
                            store.deleteSticker(stickerID: sticker.id)
                            dismiss()
                        } label: {
                            Label("Delete Custom Sticker", systemImage: "trash")
                        }
                    }
                }
            }
            .navigationTitle("Edit Sticker")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let parsed = keywordsText
                            .split(separator: ",")
                            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
                            .filter { !$0.isEmpty }
                        store.updateKeywords(for: sticker.id, title: title, keywords: parsed)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
