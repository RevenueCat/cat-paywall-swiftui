import Model

/// Pure access rules behind an article tap. Shared by the home grid and bookmarks.
public enum ArticleAccess {
    /// A premium article is never opened without the entitlement.
    public static func requiresPremiumPaywall(article: Article, isEntitled: Bool) -> Bool {
        article.premium && !isEntitled
    }

    /// The daily free quota is spent. Sent to the `article_opened` checkpoint; its rules decide what to serve.
    public static func isDailyLimitReached(
        todayReadCount: Int,
        dailyLimit: Int = CatConstants.freeArticlesPerDay
    ) -> Bool {
        todayReadCount >= dailyLimit
    }
}
