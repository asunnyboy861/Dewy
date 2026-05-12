# Pricing Configuration

## Monetization Model: Free + Non-Consumable IAP (One-Time Pro Purchase)

- **App Download**: Free
- **IAP Type**: Non-Consumable (one-time purchase)
- **Subscription**: None
- **Strategy**: Free tier (up to 3 plants) + Pro upgrade ($2.99 one-time)

## App Store Connect Pricing

- **Price Tier**: Free (App Download)
- **IAP Price Tier**: Tier 3 ($2.99)

## IAP Product

### Pro Upgrade (Non-Consumable)
- **Reference Name**: Dewy Pro
- **Product ID**: `com.zzoutuo.Dewy.pro`
- **Price**: $2.99 (one-time purchase)
- **Display Name**: Dewy Pro
- **Description**: Unlock unlimited plants and all premium features
- **Localization**: English (US)

## Free Tier Features
- Add up to 3 plants
- Watering reminder notifications
- Watering record history
- Built-in plant database search (200+ species)
- Home Screen Widget (small + medium)
- Photo capture for plants
- Completely offline, zero data upload
- Zero ads, zero tracking

## Pro Tier Features (Unlocked by IAP)
- Unlimited plant count
- Fertilize reminders
- Smart watering suggestions (SmartSchedule Engine)
- iCloud multi-device sync
- Care history calendar view
- Custom notification time
- Data export (JSON/CSV)
- More widget styles

## Free Tier Limit Enforcement
- When user attempts to add a 4th plant on free tier, show Pro upgrade prompt
- Pro features gated by `isPro` boolean stored via StoreKit transaction

## Policy Pages Required
- Support Page: Yes
- Privacy Policy: Yes
- Terms of Use: Yes (required for apps with IAP)

## Apple IAP Compliance Checklist
- [x] Pricing clearly stated ($2.99 one-time)
- [x] Restore purchases functionality implemented
- [x] No dark patterns or forced upgrades
- [x] Free tier provides genuine value (3 plants with full core features)
- [x] Pro features clearly listed
- [x] Non-consumable purchase persists across devices via StoreKit
