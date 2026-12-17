# 6. Slide-to-unlock paywall

## Goal

Understand the custom paywall screen and choose the package it buys. The screen embeds your dashboard paywall full screen and adds a "Slide to subscribe" control that buys the default offering's first package directly, without a purchase button in the paywall.

## Steps

There is no separate dashboard object for this screen. It reuses the default offering (chapter 3) and its paywall (chapter 4).

1. Open **Product catalog** > **Offerings** and open your default offering.
2. If it has more than one package, click **Edit** and drag the package the slider should buy to the top of the list. The SDK returns packages in this order.
3. Click **Save**.

Exit offers do not apply here, because the paywall is embedded rather than presented.

## Where this lives in the code

- `CatArticlesKit/Sources/FeaturePaywalls/PaywallsScreen.swift`: `PaywallsScreen` embeds `PaywallView(offering:)`. `PaywallsModel.purchaseFirstPackage(of:)` buys `offering.availablePackages.first` and closes the screen only on a real, non-cancelled purchase.
- `CatArticlesKit/Sources/DesignSystem/SlideToUnlock.swift`: the slide control.
- `CatArticlesKit/Sources/FeatureArticle/ArticleScreen.swift`: the promo sheet "You've reached today's free limit" with a **Subscribe** button that opens this screen.

## Check it works

Start as a free reader (see [Testing tips](README.md#testing-tips)).

1. Open free articles from Home until you have read 3 today. On the third article, a sheet says "You've reached today's free limit" and shows your first package's price.
2. Tap **Subscribe**. The slide-to-unlock screen opens with your paywall behind the slider.
3. Drag **Slide to subscribe** to the end. The Test Store dialog appears.
4. Tap **Cancel**. The slider resets.
5. Slide again and tap **Test valid purchase**. The screen closes and you are back on the article. Go back to Home: the quota banner is gone.
