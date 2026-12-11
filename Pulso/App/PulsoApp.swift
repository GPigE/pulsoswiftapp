import FirebaseCore
import GoogleMobileAds
import SwiftUI

@main
struct PulsoApp: App {
    @StateObject private var auth: AuthService
    @StateObject private var activities: ActivityStore

    init() {
        FirebaseApp.configure()
        MobileAds.shared.start(completionHandler: nil)
        _auth = StateObject(wrappedValue: AuthService())
        _activities = StateObject(wrappedValue: ActivityStore())
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(auth)
                .environmentObject(activities)
                .tint(.pulsoPrimary)
        }
    }
}
