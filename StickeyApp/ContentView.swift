import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            PlaygroundView()
                .tabItem {
                    Label("Try It", systemImage: "sparkles.rectangle.stack")
                }
                .tag(0)

            StickerLibraryView(onRequestCreate: { selectedTab = 2 })
                .tabItem {
                    Label("Stickers", systemImage: "face.smiling")
                }
                .tag(1)

            StickerCreatorView(onSaved: { selectedTab = 1 })
                .tabItem {
                    Label("Create", systemImage: "plus.circle.fill")
                }
                .tag(2)

            SetupGuideView()
                .tabItem {
                    Label("Keyboard", systemImage: "keyboard")
                }
                .tag(3)
        }
        .tint(.pink)
    }
}
