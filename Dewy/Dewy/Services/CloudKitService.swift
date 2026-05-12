import Foundation
import SwiftData

@MainActor
final class CloudKitService {
    static let shared = CloudKitService()

    private init() {}

    var isSyncEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "cloudkit_sync_enabled") }
        set { UserDefaults.standard.set(newValue, forKey: "cloudkit_sync_enabled") }
    }

    func enableSync() {
        isSyncEnabled = true
    }

    func disableSync() {
        isSyncEnabled = false
    }
}
