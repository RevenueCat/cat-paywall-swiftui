import Foundation

enum Configuration {
    /// Your RevenueCat **App Store** API key (starts with `appl_`).
    ///
    /// Get it from the RevenueCat dashboard → Project Settings → API Keys.
    /// Without a real key the article feed (a public gist) still loads, but opening an article from
    /// Home and toggling a bookmark go through checkpoints, which need this key and one successful
    /// configuration fetch. Until then the SDK shows an error alert and nothing opens.
    static let revenueCatAPIKey = "appl_YOUR_REVENUECAT_API_KEY"
}
