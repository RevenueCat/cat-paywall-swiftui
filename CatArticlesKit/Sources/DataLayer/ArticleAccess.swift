import Model

/// What tapping an article on the home grid should do.
public enum ArticleAccess: Equatable, Sendable {
    /// Premium article without the entitlement: present the premium paywall.
    case premiumPaywall
    /// Every other tap: pass the `article_opened` checkpoint, whose rules decide what to serve.
    case checkpoint(dailyLimitReached: Bool)

    /// The premium check runs first, so a premium article the reader cannot open never reaches the checkpoint.
    public static func evaluate(
        article: Article,
        isEntitled: Bool,
        todayReadCount: Int,
        dailyLimit: Int = CatConstants.freeArticlesPerDay
    ) -> ArticleAccess {
        if requiresPremiumPaywall(article: article, isEntitled: isEntitled) { return .premiumPaywall }
        let limitReached = isDailyLimitReached(todayReadCount: todayReadCount, dailyLimit: dailyLimit)
        return .checkpoint(dailyLimitReached: limitReached)
    }

    /// The premium part of `evaluate` on its own, for entry points without a checkpoint.
    public static func requiresPremiumPaywall(article: Article, isEntitled: Bool) -> Bool {
        article.premium && !isEntitled
    }

    public static func isDailyLimitReached(
        todayReadCount: Int,
        dailyLimit: Int = CatConstants.freeArticlesPerDay
    ) -> Bool {
        todayReadCount >= dailyLimit
    }
}
