import Testing
import Model
import DataLayer

struct ArticleAccessTests {
    private let limit = CatConstants.freeArticlesPerDay

    private func article(premium: Bool) -> Article {
        Article(title: "Cat", content: "", description: "", author: "", date: "", cover: "", premium: premium)
    }

    @Test func premiumPartLocksOnlyPremiumArticlesWithoutEntitlement() {
        #expect(ArticleAccess.requiresPremiumPaywall(article: article(premium: true), isEntitled: false))
        #expect(!ArticleAccess.requiresPremiumPaywall(article: article(premium: true), isEntitled: true))
        #expect(!ArticleAccess.requiresPremiumPaywall(article: article(premium: false), isEntitled: false))
        #expect(!ArticleAccess.requiresPremiumPaywall(article: article(premium: false), isEntitled: true))
    }

    @Test func dailyLimitIsNotReachedBelowQuota() {
        #expect(!ArticleAccess.isDailyLimitReached(todayReadCount: 0))
        #expect(!ArticleAccess.isDailyLimitReached(todayReadCount: limit - 1))
    }

    @Test(arguments: [CatConstants.freeArticlesPerDay, CatConstants.freeArticlesPerDay + 4])
    func dailyLimitIsReachedAtOrAboveQuota(todayReadCount: Int) {
        #expect(ArticleAccess.isDailyLimitReached(todayReadCount: todayReadCount))
    }

    @Test func dailyLimitHonorsAnExplicitLimit() {
        #expect(!ArticleAccess.isDailyLimitReached(todayReadCount: 4, dailyLimit: 5))
        #expect(ArticleAccess.isDailyLimitReached(todayReadCount: 5, dailyLimit: 5))
    }

    @Test func freeQuotaIsThree() {
        #expect(limit == 3)
    }

    /// Rules are keyed by these names in the dashboard and shared with the other Cat samples.
    @Test func checkpointNamesMatchTheDashboardRules() {
        #expect(CatConstants.articleOpenedCheckpoint == "article_opened")
        #expect(CatConstants.bookmarkTappedCheckpoint == "bookmark_tapped")
        #expect(CatConstants.dailyLimitReachedVariable == "daily_limit_reached")
    }
}
