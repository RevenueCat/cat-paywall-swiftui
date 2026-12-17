# 8. Checkpoints

## Goal

Let the dashboard decide what happens at two moments in the app, with Targeting by Checkpoint:

- A free reader who has used today's 3 free articles taps another article: show a hard paywall.
- A free reader taps a bookmark: show the same hard paywall.

Readers with `premium` pass straight through both.

## Before you start

- Your project is enrolled in the Targeting by Checkpoint beta, on a Pro or Enterprise plan. Once it is enrolled, the sidebar shows **Flows and Paywalls** where it used to show **Paywalls**. If you still see **Paywalls**, ask your RevenueCat contact to enroll the project.
- The app uses `purchases-ios` 5.110.0 or later. This sample pins `from: "5.110.0"` in `project.yml` and `CatArticlesKit/Package.swift`.
- You finished chapters 1 to 4: the `premium` entitlement, a default offering, and a published paywall.

## What the app sends

| Checkpoint | When the app calls it | Custom variables | What runs when the reader passes |
| ---------- | --------------------- | ---------------- | -------------------------------- |
| `article_opened` | Every article tap on Home, except a premium-only article the reader can't open yet. That one keeps the chapter 5 paywall, because Flows served at a Checkpoint never show exit offers. Called for subscribers too. | `daily_limit_reached`: `true` when today's read count is 3 or more | The article opens, if Home is still the current screen. |
| `bookmark_tapped` | Every bookmark tap, on a Home card and on the article screen. Called for every reader. | None | The bookmark is set to the state the reader tapped for, but only if `premium` is active in the result's `CustomerInfo`. Bookmarks stay a premium feature even if a rule serves a soft paywall or no rule matches. |

The quota threshold of 3 stays in the app. Rules can compare a number variable only with "is" and "is not", so the app sends a boolean and the dashboard decides what to serve.

## Steps

### 1. Let the app register the Checkpoints

A Checkpoint appears in the dashboard the first time the SDK reaches it. The Flow editor in step 3 also lets you pick an offering that already has a paywall only once the project has a Checkpoint.

1. Run the app with your API key and a network connection.
2. As a free reader, tap a free article on Home, go back, and tap a bookmark icon. With no rules yet, the article opens and the bookmark tap does nothing.
3. `article_opened` and `bookmark_tapped` now exist in your project, and the **Checkpoints** picker of a new rule lists them.

### 2. Create the custom variable

Rules can only target custom variables that already exist in the project.

1. Open any paywall in the editor, for example your default offering's paywall: **Product catalog** > **Offerings** > your offering > **Flows and Paywalls** tab.
2. Select a screen on the canvas, then open **Screen logic** in the left sidebar. The docs call it **Paywall logic**. It stays disabled until a screen is selected.
3. Select the **Variables** tab and click **Create variable**.
4. Set **Type** to **Boolean**, **Name** to `daily_limit_reached`, and **Default value** to `false`. Click **Create**.

Custom variables belong to the whole project, so you create this one only once.

### 3. Create the hard paywall Flow

Duplicate the paywall instead of changing it. The default offering's paywall stays as it is for the premium-article paywall (chapter 5) and the slide-to-unlock screen (chapter 6), and only the Checkpoint rules serve the copy. The steps below assume Targeting by Checkpoint is enabled, so the paywall list is called **Flows and Paywalls**.

1. In the sidebar, open **Flows and Paywalls**.
2. On your paywall's row, open the three-dot menu and choose **Duplicate to this project**.
3. Set **Duplicated paywall name** to, for example, `Cat Articles hard paywall`. Leave **Duplicate offering** unchecked so the copy uses the same offering. Click **Duplicate paywall**. The copy appears in the inactive list.
4. The copy opens in the editor. In the left sidebar, open **Settings** and check that **Offering** shows your default offering. If it is empty, choose it. The original paywall stays the offering's default Flow, and the copy reaches readers only through Targeting rules.
5. Select the paywall screen. In **Paywall properties**, under **Gating access**, set **Type** to **Hard**.
6. In **Unlocked by**, choose `premium`. If `premium` is your project's only entitlement, the field is hidden and the paywall is gated on `premium` automatically.
7. Click **Publish**.

### 4. Rule for `article_opened`

1. In the sidebar, open **Targeting** and click **New rule**.
2. **Checkpoints**: choose `article_opened`. If you skipped step 1, choose **New checkpoint**, enter `article_opened` as the **Name**, and click **Save checkpoint**. The identifier must match the app exactly, including case.
3. **Audience**: click the audience and set **Audience source** to **Custom filters**. Add these two conditions in the same group, so both must match:
   - **Active entitlements** **does not contain** `premium`.
   - Click **Add condition**, then pick `daily_limit_reached` under **Custom variables**, **is**, `true`.

   Click **Apply**.
4. **Flow**: choose `Cat Articles hard paywall`.
5. The rule is saved as an inactive draft. The docs show a **Save draft** button for this step. The current dashboard saves the draft automatically once you pick a Checkpoint, so click **Save draft** only if your dashboard shows it.
6. Click **Make live**. The rule goes live right away. If the Flow were still a draft, this would publish it too.

### 5. Rule for `bookmark_tapped`

1. In **Targeting**, click **New rule**.
2. **Checkpoints**: choose `bookmark_tapped`, or create it with **New checkpoint** as above.
3. **Audience**: **Custom filters** with one condition: **Active entitlements** **does not contain** `premium`. Click **Apply**.
4. **Flow**: choose `Cat Articles hard paywall`.
5. Click **Make live**.

### Rule order

Rules at a Checkpoint run top to bottom, and the first match wins. Each Checkpoint has its own order. The two rules above sit on different Checkpoints, so they never compete. If you later add another rule at the same Checkpoint, such as an **All customers** catch-all, keep it below and give it the same **Active entitlements** condition, or subscribers will match it. To reorder, click **Order rules** for that Checkpoint, then **Save order**.

### With no rules

When no live rule matches, nothing is shown and the app continues right away:

- Free articles open past the quota at the tap. The article screen still shows the "You've reached today's free limit" promo sheet once 3 articles were read today.
- Bookmark taps do nothing for free readers, because the app re-checks `premium` before it saves a bookmark.

If the SDK has never fetched the rules, for example on a first launch with no network, it shows an error dialog and the app does not continue.

## Where this lives in the code

- `CatArticlesKit/Sources/DataLayer/Constants.swift`: `CatConstants.articleOpenedCheckpoint = "article_opened"`, `CatConstants.bookmarkTappedCheckpoint = "bookmark_tapped"`, `CatConstants.dailyLimitReachedVariable = "daily_limit_reached"`, and the threshold `CatConstants.freeArticlesPerDay = 3`.
- `CatArticlesKit/Sources/FeaturePaywalls/CatCheckpoints.swift`: `CatCheckpoints.articleOpened(dailyLimitReached:onPassed:)` calls `Purchases.shared.checkpoint(_:customVariables:)` with `daily_limit_reached`; `CatCheckpoints.bookmarkTapped(_:in:)` calls `Purchases.shared.checkpoint(_:)`. It toggles the bookmark only when `result.hasEntitlement("premium")` is true and the bookmark still has the state the reader tapped. `open(_:)` in `HomeScreen.swift` pushes the article only while Home is the stack root. The beta API is opted in with `@_spi(Experimental) import RevenueCatUI`.
- `CatArticlesKit/Sources/DataLayer/ArticleAccess.swift`: `ArticleAccess.evaluate(article:isEntitled:todayReadCount:)` returns `.premiumPaywall` or `.checkpoint(dailyLimitReached:)`, built from `requiresPremiumPaywall(article:isEntitled:)` and `isDailyLimitReached(todayReadCount:)`.
- Call sites: `open(_:)` and `toggleBookmark(_:)` in `CatArticlesKit/Sources/FeatureHome/HomeScreen.swift`, and `toggleBookmark()` in `CatArticlesKit/Sources/FeatureArticle/ArticleScreen.swift`.
- Flows use the default presentation, a sheet. The app passes no custom paywall or error presenter.

## Check it works

Start as a free reader who has read nothing today: use the full reset in [Testing tips](README.md#testing-tips). Relaunch the app after you make the rules live.

1. From Home, read 3 free articles (no **Premium** pill). On the third one, a sheet about today's free limit appears: swipe it away without tapping **Subscribe**. The banner on Home switches to the daily limit message.
2. Tap a fourth free article. The hard paywall opens as a sheet.
3. Close it with its close button or swipe it down. You stay on Home and the article does not open.
4. Tap the bookmark icon on any card. The same hard paywall opens. Close it. Nothing is bookmarked.
5. Tap the fourth article again and buy in the paywall: tap **Test valid purchase** in the Test Store dialog. The paywall closes and the article opens.
6. Become a free reader again with any reset from Testing tips, then tap a bookmark icon and buy. The paywall closes, the icon fills, and the article is listed on the **Bookmarks** screen.
7. In **Targeting**, open the `article_opened` rule's menu and choose **Make inactive**. Become a free reader again and relaunch the app. Tap free articles until you have read more than 3 today: every one opens, and the article screen shows the promo sheet.

If nothing appears at a Checkpoint, check that the rule is live, that the identifiers match exactly, and read the SDK debug log in the Xcode console. It says why nothing was shown.
