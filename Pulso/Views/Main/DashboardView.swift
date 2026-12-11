import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var auth: AuthService
    @EnvironmentObject private var store: ActivityStore
    @Binding var selectedTab: AppTab
    @State private var showingAdd = false

    private var weekActivities: [Activity] {
        let now = Date()
        return store.activities.filter { ActivityFilter.week.includes($0.date, now: now) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                if store.isLoading && store.activities.isEmpty {
                    ProgressView("Cargando actividades…")
                        .frame(maxWidth: .infinity)
                        .padding(.top, 48)
                } else {
                    if let message = store.errorMessage {
                        ErrorBanner(message: message, retryTitle: "Reintentar") { store.retry() }
                    }
                    WeekCard(activities: weekActivities)
                    statsRow
                    quickActions
                    recentSection
                }
            }
            .padding(20)
        }
        .background(Color.pulsoSurface.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) { AdBannerSlot() }
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: Activity.self) { ActivityDetailView(activity: $0) }
        .sheet(isPresented: $showingAdd) { AddActivityView() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Hola, \(auth.user?.firstName ?? "")")
                .font(.system(size: 28, weight: .black))
                .foregroundStyle(Color.pulsoInk)
                .lineLimit(1)
                .accessibilityIdentifier("dashboard.greeting")
            Text("Tu resumen de actividad")
                .foregroundStyle(Color.pulsoMuted)
        }
        .padding(.top, 8)
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            StatCard(icon: "figure.run", value: "\(store.activities.count)", label: "Actividades")
            StatCard(icon: "ruler", value: Formatters.km(store.activities.totalKm), label: "Km totales")
            StatCard(icon: "speedometer", value: Formatters.pace(store.activities.averagePace), label: "Ritmo prom.")
        }
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(text: "Accesos rápidos")
            HStack(spacing: 10) {
                QuickActionButton(
                    icon: "clock.arrow.circlepath",
                    title: "Mis actividades",
                    subtitle: "Historial y filtros",
                    identifier: "dashboard.activities"
                ) {
                    selectedTab = .activities
                }
                QuickActionButton(
                    icon: "plus.circle",
                    title: "Registrar",
                    subtitle: "Nueva carrera",
                    identifier: "dashboard.add"
                ) {
                    showingAdd = true
                }
            }
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionTitle(text: "Recientes")
                Spacer()
                if !store.activities.isEmpty {
                    Button("Ver todas") { selectedTab = .activities }
                        .font(.subheadline.weight(.semibold))
                }
            }
            if store.activities.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "figure.run")
                        .font(.system(size: 30))
                        .foregroundStyle(Color.pulsoMuted)
                    Text("Aún no registras actividades.")
                        .font(.headline)
                        .foregroundStyle(Color.pulsoInk)
                    Text("Registra tu primera carrera desde Accesos rápidos.")
                        .font(.subheadline)
                        .foregroundStyle(Color.pulsoMuted)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .pulsoCard(padding: 20)
            } else {
                ForEach(store.activities.prefix(3)) { activity in
                    NavigationLink(value: activity) {
                        ActivityRowContent(activity: activity)
                            .pulsoCard(padding: 12)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct WeekCard: View {
    let activities: [Activity]

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("Últimos 7 días")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.85))
                Text("\(Formatters.km(activities.totalKm)) km")
                    .font(.system(size: 38, weight: .black))
                    .foregroundStyle(.white)
                Text("\(activities.count) \(activities.count == 1 ? "carrera" : "carreras") · \(Formatters.duration(activities.totalMinutes))")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
            }
            Spacer()
            Image(systemName: "flame.fill")
                .font(.system(size: 54))
                .foregroundStyle(.white.opacity(0.35))
                .accessibilityHidden(true)
        }
        .padding(20)
        .background(LinearGradient.pulso, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: Color.pulsoPrimary.opacity(0.3), radius: 12, y: 6)
        .accessibilityElement(children: .combine)
    }
}

private struct QuickActionButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let identifier: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.pulsoPrimary)
                    .frame(width: 40, height: 40)
                    .background(Color.pulsoPrimary.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.weight(.heavy))
                        .foregroundStyle(Color.pulsoInk)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(Color.pulsoMuted)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .pulsoCard()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }
}
