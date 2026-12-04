import SwiftUI

struct SetupGuideView: View {
    @EnvironmentObject private var store: StickerStore
    @State private var testFieldText = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    stepRow(
                        number: "1",
                        title: "Open iOS Settings",
                        detail: "Tap the button below or go to Settings → General → Keyboard → Keyboards."
                    )
                    stepRow(
                        number: "2",
                        title: "Add Stickey Keyboard",
                        detail: "Tap \"Add New Keyboard…\" and select Stickey."
                    )
                    stepRow(
                        number: "3",
                        title: "Turn on Allow Full Access",
                        detail: "Tap Stickey in your Keyboards list and enable \"Allow Full Access\" so stickers can copy to your clipboard and sync custom stickers from this app."
                    )
                    stepRow(
                        number: "4",
                        title: "Switch Keyboards & Type",
                        detail: "Tap the Globe 🌐 key in any app, type keywords like \"fire\" or \"lol\", and tap a suggested sticker!"
                    )

                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Open iOS Settings", systemImage: "gear")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.pink)
                    .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                } header: {
                    Text("Enable Stickey Everywhere")
                }

                Section {
                    TextField("Switch to Stickey 🌐 and test typing here...", text: $testFieldText)
                } header: {
                    Text("Test Your Keyboard")
                } footer: {
                    Text("Once Stickey is enabled, switch to it with the Globe key here and type \"lol\", \"fire\", or \"cat\".")
                }

                Section {
                    Toggle("Replace keyword on sticker tap", isOn: $store.preferences.replaceKeywordOnTap)
                    Toggle("Show recents & favorites when empty", isOn: $store.preferences.showRecentsWhenEmpty)
                    Toggle("Haptic feedback", isOn: $store.preferences.hapticsEnabled)
                    Toggle("Auto-capitalization", isOn: $store.preferences.autoCapitalization)
                } header: {
                    Text("Keyboard Behavior")
                } footer: {
                    Text("Changes sync immediately to your Stickey keyboard via App Groups.")
                }

                Section {
                    HStack {
                        Label("Privacy", systemImage: "lock.shield.fill")
                            .foregroundStyle(.green)
                        Spacer()
                        Text("100% On-Device")
                            .foregroundStyle(.secondary)
                    }
                } footer: {
                    Text("Stickey matches keywords completely offline on your iPhone. Nothing you type is ever sent to a server.")
                }
            }
            .navigationTitle("Keyboard Setup")
        }
    }

    private func stepRow(number: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.caption.bold())
                .foregroundStyle(.white)
                .frame(width: 24, height: 24)
                .background(Color.pink, in: Circle())
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 3)
    }
}
