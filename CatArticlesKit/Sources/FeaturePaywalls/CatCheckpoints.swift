import DataLayer
import RevenueCat
@_spi(Experimental) import RevenueCatUI

/// Targeting by Checkpoint entry points. The dashboard's rules decide what, if anything, each
/// checkpoint presents; the follow-up runs only once the reader may continue.
@MainActor
public enum CatCheckpoints {
    /// Home article tap, for every article except a premium one the reader cannot open yet.
    public static func articleOpened(dailyLimitReached: Bool, onPassed: @escaping @MainActor () -> Void) {
        Purchases.shared.checkpoint(
            CatConstants.articleOpenedCheckpoint,
            customVariables: [CatConstants.dailyLimitReachedVariable: .bool(dailyLimitReached)]
        ) { _ in
            onPassed()
        }
    }

    /// Bookmark toggle tap. A checkpoint also passes when no rule matched or a soft paywall was
    /// closed, so this re-checks `premium` to keep bookmarks a premium feature.
    public static func bookmarkTapped(_ title: String, in bookmarks: BookmarksStore) {
        // A double tap passes twice when nothing is presented; each tap applies only the change it saw.
        let wasBookmarked = bookmarks.isBookmarked(title)
        Purchases.shared.checkpoint(CatConstants.bookmarkTappedCheckpoint) { result in
            guard result.hasEntitlement(CatConstants.premiumEntitlementID),
                  bookmarks.isBookmarked(title) == wasBookmarked else { return }
            bookmarks.toggle(title)
        }
    }
}
