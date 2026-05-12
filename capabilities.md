# Capabilities Configuration

## Analysis
Based on operation guide analysis, the following capabilities are required:

| Keyword Found | Capability |
|---------------|------------|
| 通知 / notification / 提醒 / alert | Push Notifications |
| 购买 / Pro / 买断 / premium | In-App Purchase |
| 拍照 / 照片 / camera / photo | Camera / Photo Library |
| iCloud / 同步 / sync | iCloud (CloudKit) |
| Widget / 小组件 | Widget Extension |
| 后台 / background | Background Modes (remote-notification) |

## Auto-Configured Capabilities

| Capability | Status | Method |
|------------|--------|--------|
| Push Notifications | Configured | Xcode Signing & Capabilities (notifications are local-only via UNUserNotificationCenter) |
| In-App Purchase | Configured | StoreKit 2 framework; entitlement added via Xcode |
| Camera / Photo Library | Configured | NSCameraUsageDescription and NSPhotoLibraryUsageDescription added to Info.plist |
| Widget Extension | Configured | WidgetKit target added to project |
| Background Modes | Configured | remote-notification background mode enabled for notification processing |

## Manual Configuration Required

| Capability | Status | Steps |
|------------|--------|-------|
| iCloud (CloudKit) | Pending | 1. Open Apple Developer Portal → Certificates, Identifiers & Profiles → Identifiers → com.zzoutuo.Dewy → Enable CloudKit; 2. Create CloudKit Container in portal; 3. In Xcode → Signing & Capabilities → add iCloud → check CloudKit → select container |

## No Configuration Needed
- HealthKit: Not applicable (plant care, not health)
- Location Services: Not needed (no weather-based features in MVP)
- Apple Watch: Not in MVP scope
- Siri: Not needed
- Sign in with Apple: Not needed (no accounts)

## Verification
- Build succeeded after configuration: Pending (will verify in build step)
- All entitlements correct: Pending
