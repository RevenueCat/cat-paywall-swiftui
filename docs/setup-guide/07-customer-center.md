# 7. Customer Center

## Goal

Let readers manage their subscription inside the app with RevenueCat's Customer Center. The app shows it from the Account screen. Customer Center is available on Pro and Enterprise plans.

## Steps

1. In the sidebar, open **Lifecycle** > **Customer Center**. If your plan does not include it, the page shows **Unlock Customer Center** instead.
2. Review the **Configuration**, **Appearance** and **Localization** tabs. The default configuration works as is: it includes cancellation, missing purchases, refund requests and plan changes, with a feedback survey on cancellation.
3. Optional: set a support email and adjust the paths and surveys. Promotional offers in Customer Center need offers created in App Store Connect, so skip them while you use the Test Store.

See [Configure Customer Center](https://www.revenuecat.com/docs/tools/customer-center/customer-center-configuration) for every option.

## Where this lives in the code

- `CatArticlesKit/Sources/FeatureAccount/AccountScreen.swift`: the **Manage Subscription** button sets `showCustomerCenter`, and a `.sheet` presents `CustomerCenterView()` from RevenueCatUI.
- The same screen signs readers in and out with `Purchases.shared.logIn(_:)` and `logOut()` through `PaywallsRepository`.

## Check it works

1. Buy a subscription first (chapter 5 or 6), so there is something to manage.
2. On Home, tap the person icon to open **Account**.
3. Tap **Manage Subscription**. The Customer Center opens as a sheet and shows your subscription.
