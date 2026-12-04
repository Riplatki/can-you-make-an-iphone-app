import PhotosUI
import SwiftUI

struct StickerCreatorView: View {
    @EnvironmentObject private var store: StickerStore
    var onSaved: () -> Void

    @State private var selectedItem: PhotosPickerItem?
    @State private var originalImage: UIImage?
    @State private var cutoutImage: UIImage?
    @State private var isProcessingCutout = false

    @State private var removeBackground = true
    @State private var addWhiteOutline = true
    @State private var caption = ""
    @State private var title = ""
    @State private var keywordsText = ""
    @State private var savedBanner = false

    private var previewImage: UIImage? {
        guard let base = (removeBackground ? (cutoutImage ?? originalImage) : originalImage) else {
            return nil
        }
        return StickerRenderer.composeCustomSticker(
            from: base,
            caption: caption,
            addWhiteBorder: addWhiteOutline,
            pixelSize: 512
        )
    }

    private var canSave: Bool {
        previewImage != nil && !parsedKeywords.isEmpty
    }

    private var parsedKeywords: [String] {
        keywordsText
            .split(separator: ",")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            .filter { !$0.isEmpty }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .fill(Color(uiColor: .secondarySystemBackground))
                                .frame(height: 220)

                            if isProcessingCutout {
                                VStack(spacing: 10) {
                                    ProgressView()
                                    Text("Lifting subject from photo...")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            } else if let preview = previewImage {
                                Image(uiImage: preview)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 196)
                            } else {
                                VStack(spacing: 8) {
                                    Image(systemName: "photo.badge.plus")
                                        .font(.system(size: 40))
                                        .foregroundStyle(.pink)
                                    Text("Pick a photo to turn into a sticker")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }

                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            Label(
                                originalImage == nil ? "Choose Photo" : "Change Photo",
                                systemImage: "photo.on.rectangle"
                            )
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.pink.opacity(0.14), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .foregroundStyle(.pink)
                        }
                        .buttonStyle(.plain)
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                }

                Section("Sticker Style") {
                    Toggle("Auto Remove Background (On-Device AI)", isOn: $removeBackground)
                    Toggle("Die-Cut White Outline", isOn: $addWhiteOutline)
                    TextField("Optional Caption (e.g. SO REAL)", text: $caption)
                }

                Section {
                    TextField("Sticker Name (e.g. My Dog)", text: $title)
                    TextField("Trigger keywords: dog, cute, puppy, goodboy", text: $keywordsText, axis: .vertical)
                        .lineLimit(2...4)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } header: {
                    Text("Keyboard Trigger Keywords")
                } footer: {
                    Text("Whenever you type any of these keywords in Messages, WhatsApp, Instagram, or TikTok, this sticker pops up right above your keyboard.")
                }

                Section {
                    Button {
                        saveSticker()
                    } label: {
                        HStack {
                            Spacer()
                            Label("Save to Keyboard", systemImage: "checkmark.circle.fill")
                                .font(.headline)
                            Spacer()
                        }
                    }
                    .disabled(!canSave)
                }
            }
            .navigationTitle("Create Sticker")
            .onChange(of: selectedItem) { _, newItem in
                guard let newItem else { return }
                Task { await loadPhoto(from: newItem) }
            }
            .alert("Sticker Added!", isPresented: $savedBanner) {
                Button("View Stickers") {
                    resetForm()
                    onSaved()
                }
                Button("Create Another") {
                    resetForm()
                }
            } message: {
                Text("Your new sticker is ready on the Stickey keyboard right away.")
            }
        }
    }

    private func loadPhoto(from item: PhotosPickerItem) async {
        guard let data = try? await item.loadTransferable(type: Data.self),
              let uiImage = UIImage(data: data) else {
            return
        }
        originalImage = uiImage
        cutoutImage = nil
        isProcessingCutout = true
        let extracted = await StickerCutoutProcessor.extractForegroundSubject(from: uiImage)
        cutoutImage = extracted
        isProcessingCutout = false
    }

    private func saveSticker() {
        guard let finalImage = previewImage else { return }
        let name = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? (parsedKeywords.first?.capitalized ?? "Custom Sticker")
            : title
        store.addCustomSticker(
            title: name,
            keywords: parsedKeywords,
            packName: "My Stickers",
            image: finalImage
        )
        savedBanner = true
    }

    private func resetForm() {
        selectedItem = nil
        originalImage = nil
        cutoutImage = nil
        caption = ""
        title = ""
        keywordsText = ""
    }
}
