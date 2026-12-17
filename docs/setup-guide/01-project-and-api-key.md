# 1. Project and API key

## Goal

Create a RevenueCat project with an app for this sample, and put the app's public API key in `App/Configuration.swift`.

## Choose a store

| | Test Store (recommended) | App Store |
| - | ------------------------ | --------- |
| Store setup | None. Every project comes with a Test Store. | App Store Connect app, subscription products, shared secret and In-App Purchase Key |
| Purchases | A RevenueCat dialog simulates the purchase. No real money. | StoreKit sandbox |
| Key prefix | `test_` | `appl_` |
| Builds | Debug builds only. The SDK crashes on purpose in a Release build that uses a Test Store key. | Debug and Release |

Never submit an app configured with a Test Store key.

## Steps

### Create the project

1. Sign in to the [RevenueCat dashboard](https://app.revenuecat.com).
2. Open the project switcher in the top left corner and click **Create new project**. Give it a name, for example `Cat Articles`.

### Option A: Test Store

3. In the sidebar, open **Apps**.
4. Copy the Test Store API key. It starts with `test_`. On a project with no store apps yet, the key sits under **Get started with a Test Store**. Once the project has store apps, it moves to the **Test configuration** section below the app list.
   - If you see a **New test store** button instead of a key, click it first. A new project normally has a Test Store already.
   - The same key is also listed on the **API keys** page.

### Option B: App Store

3. In the sidebar, open **Apps**, click **New app** (**New app configuration** on a project with no store apps yet), then choose **App Store**.
4. Enter the **App name** and the **App Bundle ID**, plus the shared secret and the In-App Purchase Key from App Store Connect. See [Connect apps and web providers](https://www.revenuecat.com/docs/projects/connect-a-store) for where to find each value.
5. In the sidebar, open **API keys**. Under **SDK API keys**, copy the key of your App Store app. It starts with `appl_`.
6. Change `PRODUCT_BUNDLE_IDENTIFIER` in `project.yml` to the bundle ID you entered.

### Put the key in the project

7. Open `App/Configuration.swift` and replace the placeholder:

   ```swift
   static let revenueCatAPIKey = "test_YOUR_TEST_STORE_KEY"   // or your appl_ key
   ```

   The comment in that file mentions the App Store key. A Test Store key works in the same place.
8. Generate the Xcode project and open it:

   ```bash
   xcodegen generate
   open CatArticles.xcodeproj
   ```

   Run `xcodegen generate` again whenever you change `project.yml`.
9. Run the `CatArticles` scheme in the Debug configuration on a simulator or device.

## Where this lives in the code

- `App/Configuration.swift`: `Configuration.revenueCatAPIKey`, the only place the key is read.
- `App/CatArticlesApp.swift`: `Purchases.logLevel = .debug` and `Purchases.configure(withAPIKey: Configuration.revenueCatAPIKey)` in the app initializer.
- `project.yml`: `PRODUCT_BUNDLE_IDENTIFIER: com.revenuecat.catpaywalls.swiftui`, and the `purchases-ios` package version.

## Check it works

1. Run the app. The Home screen shows the article grid and the banner `0 / 3 free articles read today`. The articles load from a public gist, so they appear even without a key.
2. The Xcode console shows the RevenueCat debug log, because the app sets `Purchases.logLevel = .debug`. Check it for API key errors.
3. Tap a free article. It opens: with no Targeting rules, the `article_opened` Checkpoint passes straight through. If an error dialog appears and nothing opens, the SDK could not fetch its configuration. Check the API key and the network, then relaunch.

Until you finish chapter 3, the paywall screens show an error because the project has no offering yet. That is expected.
