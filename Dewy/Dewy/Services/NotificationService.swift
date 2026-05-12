import Foundation
import UserNotifications

@MainActor
final class NotificationService: @unchecked Sendable {
    static let shared = NotificationService()

    private let center = UNUserNotificationCenter.current()

    private init() {}

    func requestAuthorization() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            return false
        }
    }

    func checkAuthorization() async -> UNAuthorizationStatus {
        let settings = await center.notificationSettings()
        return settings.authorizationStatus
    }

    func registerCategories() {
        let wateredAction = UNNotificationAction(
            identifier: AppConstants.notificationActionWatered,
            title: "Watered",
            options: .foreground
        )
        let snoozeAction = UNNotificationAction(
            identifier: AppConstants.notificationActionSnooze,
            title: "Remind Later",
            options: []
        )
        let category = UNNotificationCategory(
            identifier: AppConstants.notificationCategoryIdentifier,
            actions: [wateredAction, snoozeAction],
            intentIdentifiers: [],
            options: .customDismissAction
        )
        center.setNotificationCategories([category])
    }

    func scheduleWateringReminder(for plant: Plant, hour: Int = AppConstants.defaultNotificationHour, minute: Int = AppConstants.defaultNotificationMinute) async {
        let content = UNMutableNotificationContent()
        content.title = "Time to Water! 💧"
        content.body = "\(plant.name) needs watering today"
        content.categoryIdentifier = AppConstants.notificationCategoryIdentifier
        content.userInfo = ["plantId": plant.id.uuidString]
        content.sound = .default

        let triggerDate = Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: plant.nextWaterDate) ?? plant.nextWaterDate
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: "water-\(plant.id.uuidString)",
            content: content,
            trigger: trigger
        )

        do {
            try await center.add(request)
        } catch {}
    }

    func scheduleSnoozeReminder(for plant: Plant) async {
        let content = UNMutableNotificationContent()
        content.title = "Reminder 💧"
        content.body = "\(plant.name) still needs watering"
        content.categoryIdentifier = AppConstants.notificationCategoryIdentifier
        content.userInfo = ["plantId": plant.id.uuidString]
        content.sound = .default

        let triggerDate = Date().adding(hours: AppConstants.snoozeHours)
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: "snooze-\(plant.id.uuidString)",
            content: content,
            trigger: trigger
        )

        do {
            try await center.add(request)
        } catch {}
    }

    func cancelReminder(for plant: Plant) {
        center.removePendingNotificationRequests(withIdentifiers: [
            "water-\(plant.id.uuidString)",
            "snooze-\(plant.id.uuidString)",
            "feed-\(plant.id.uuidString)"
        ])
    }

    func scheduleFeedReminder(for plant: Plant, hour: Int = AppConstants.defaultNotificationHour, minute: Int = AppConstants.defaultNotificationMinute) async {
        guard let nextFeedDate = plant.nextFeedDate else { return }

        let content = UNMutableNotificationContent()
        content.title = "Time to Fertilize! 🌱"
        content.body = "\(plant.name) needs fertilizer today"
        content.categoryIdentifier = AppConstants.notificationCategoryIdentifier
        content.userInfo = ["plantId": plant.id.uuidString, "isFeed": true]
        content.sound = .default

        let triggerDate = Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: nextFeedDate) ?? nextFeedDate
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: "feed-\(plant.id.uuidString)",
            content: content,
            trigger: trigger
        )

        do {
            try await center.add(request)
        } catch {}
    }

    func rescheduleAllReminders(plants: [Plant], hour: Int, minute: Int) async {
        center.removeAllPendingNotificationRequests()
        for plant in plants {
            await scheduleWateringReminder(for: plant, hour: hour, minute: minute)
            if plant.isPro {
                await scheduleFeedReminder(for: plant, hour: hour, minute: minute)
            }
        }
    }
}
