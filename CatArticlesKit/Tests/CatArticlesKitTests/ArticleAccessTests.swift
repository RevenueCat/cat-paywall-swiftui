import Testing
import Model
import DataLayer

struct ArticleAccessTests {
    private let limit = CatConstants.freeArticlesPerDay

    private func article(premium: Bool) -> Article {
        Article(title: "Cat", content: "", description: "", author: "", date: "", cover: "", premium: premium)
    }

    @Test(arguments: [0, CatConstants.freeArticlesPerDay, CatConstants.freeArticlesPerDay + 4])
    func nonEntitledUserGetsPremiumPaywallForPremiumArticleAtAnyCount(todayReadCount: Int) {
        let access = ArticleAccess.evaluate(
            article: article(premium: true), isEntitled: false, todayReadCount: todayReadCount
        )
        #expect(access == .premiumPaywall)
    }

    @Test(arguments: [false, true])
    func entitledUserAtQuotaPassesCheckpointWithLimitReached(premium: Bool) {
        let access = ArticleAccess.evaluate(article: article(premium: premium), isEntitled: true, todayReadCount: limit)
        #expect(access == .checkpoint(dailyLimitReached: true))
    }

    @Test func nonEntitledUserUnderQuotaPassesCheckpointWithLimitNotReached() {
        let access = ArticleAccess.evaluate(
            article: article(premium: false), isEntitled: false, todayReadCount: limit - 1
        )
        #expect(access == .checkpoint(dailyLimitReached: false))
    }

    @Test func nonEntitledUserAtQuotaPassesCheckpointWithLimitReached() {
        let access = ArticleAccess.evaluate(article: article(premium: false), isEntitled: false, todayReadCount: limit)
        #expect(access == .checkpoint(dailyLimitReached: true))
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
}
