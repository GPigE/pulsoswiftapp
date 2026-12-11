import SwiftUI

enum AppTab: Hashable {
    case home
    case activities
    case profile
}

struct MainTabView: View {
    @State private var selection: AppTab = .home

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack {
                DashboardView(selectedTab: $selection)
            }
            .tabItem { Label("Inicio", systemImage: "house.fill") }
            .tag(AppTab.home)

            NavigationStack {
                ActivitiesView()
            }
            .tabItem { Label("Actividades", systemImage: "figure.run") }
            .tag(AppTab.activities)

            NavigationStack {
                ProfileView()
            }
            .tabItem { Label("Perfil", systemImage: "person.crop.circle") }
            .tag(AppTab.profile)
        }
        .tint(.pulsoPrimary)
    }
}
