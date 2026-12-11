import SwiftUI

struct RootView: View {
    @EnvironmentObject private var auth: AuthService
    @EnvironmentObject private var activities: ActivityStore
    @State private var splashFinished = false

    private var showsSplash: Bool { !splashFinished || auth.isRestoring }

    var body: some View {
        ZStack {
            if showsSplash {
                SplashView()
                    .transition(.opacity)
            } else if auth.user != nil {
                MainTabView()
                    .transition(.opacity)
            } else {
                NavigationStack {
                    LoginView()
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: showsSplash)
        .animation(.easeInOut(duration: 0.35), value: auth.user?.uid)
        .task {
            try? await Task.sleep(for: .seconds(2))
            splashFinished = true
        }
        .onChange(of: auth.user?.uid, initial: true) { _, uid in
            activities.bind(to: uid)
        }
    }
}
