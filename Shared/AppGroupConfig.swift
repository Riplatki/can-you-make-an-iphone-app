import Foundation

enum AppGroupConfig {
    /// Update this App Group ID to match your Xcode Signing & Capabilities team prefix if you change the bundle ID.
    static let suiteName = "group.com.stickey.app"

    static var sharedContainerURL: URL {
        if let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: suiteName) {
            return groupURL
        }
        // Fallback when running unsigned in Simulator without an active App Group provisioning profile.
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    static var sharedDefaults: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }
}
