import Foundation
import SwiftData
import WidgetKit

@MainActor
@Observable
final class SettingsViewModel {
    var notificationHour: Int {
        didSet {
            UserDefaults.standard.set(notificationHour, forKey: "notification_hour")
        }
    }
    var notificationMinute: Int {
        didSet {
            UserDefaults.standard.set(notificationMinute, forKey: "notification_minute")
        }
    }
    var isPro: Bool {
        StoreKitService.shared.isPro
    }
    var isCloudSyncEnabled: Bool {
        CloudKitService.shared.isSyncEnabled
    }

    var notificationTimeString: String {
        String(format: "%d:%02d", notificationHour, notificationMinute)
    }

    init() {
        let hour = UserDefaults.standard.integer(forKey: "notification_hour")
        self.notificationHour = hour == 0 ? AppConstants.defaultNotificationHour : hour
        self.notificationMinute = UserDefaults.standard.integer(forKey: "notification_minute")
    }

    func rescheduleAllNotifications(plants: [Plant]) async {
        await NotificationService.shared.rescheduleAllReminders(plants: plants, hour: notificationHour, minute: notificationMinute)
        WidgetCenter.shared.reloadAllTimelines()
    }

    func purchasePro() async -> Bool {
        await StoreKitService.shared.purchasePro()
    }

    func restorePurchases() async {
        await StoreKitService.shared.restorePurchases()
    }

    func toggleCloudSync(_ enabled: Bool) {
        if enabled {
            CloudKitService.shared.enableSync()
        } else {
            CloudKitService.shared.disableSync()
        }
    }

    func exportData(plants: [Plant], format: String) -> URL? {
        do {
            if format == "json" {
                return try DataExportService.shared.exportAsJSON(plants: plants)
            } else {
                return try DataExportService.shared.exportAsCSV(plants: plants)
            }
        } catch {
            return nil
        }
    }
}
