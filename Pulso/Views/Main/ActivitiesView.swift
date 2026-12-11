import SwiftUI

struct ActivitiesView: View {
    @EnvironmentObject private var store: ActivityStore
    @State private var filter: ActivityFilter = .all
    @State private var showingAdd = false
    @State private var pendingDelete: Activity?
    @State private var deleteError: String?

    private var filtered: [Activity] {
        let now = Date()
        return store.activities.filter { filter.includes($0.date, now: now) }
    }

    private var summary: String {
        let count = filtered.count
        return "\(count) \(count == 1 ? "actividad" : "actividades") · \(Formatters.km(filtered.totalKm)) km"
    }

    var body: some View {
        List {
            Section {
                Picker("Periodo", selection: $filter) {
                    ForEach(ActivityFilter.allCases) { option in
                        Text(option.label).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("activities.filter")
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
            } footer: {
                Text(summary)
                    .font(.footnote.weight(.semibold))
            }

            if let message = store.errorMessage {
                Section {
                    ErrorBanner(message: message, retryTitle: "Reintentar") { store.retry() }
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
            }

            if store.isLoading && store.activities.isEmpty {
                Section {
                    ProgressView("Cargando actividades…")
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                }
            } else if filtered.isEmpty {
                Section {
                    ContentUnavailableView {
                        Label("Sin actividades", systemImage: "figure.run")
                    } description: {
                        Text("No hay carreras en este periodo. Toca + para registrar una.")
                    }
                    .listRowBackground(Color.clear)
                }
            } else {
                Section {
                    ForEach(filtered) { activity in
                        NavigationLink(value: activity) {
                            ActivityRowContent(activity: activity)
                        }
                        .accessibilityIdentifier("activity.row")
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                pendingDelete = activity
                            } label: {
                                Label("Eliminar", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.pulsoSurface.ignoresSafeArea())
        .navigationTitle("Mis actividades")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingAdd = true
                } label: {
                    Label("Registrar carrera", systemImage: "plus")
                }
                .accessibilityIdentifier("activities.add")
            }
        }
        .safeAreaInset(edge: .bottom) { AdBannerSlot() }
        .navigationDestination(for: Activity.self) { ActivityDetailView(activity: $0) }
        .sheet(isPresented: $showingAdd) { AddActivityView() }
        .confirmationDialog(
            "¿Eliminar esta actividad?",
            isPresented: Binding(
                get: { pendingDelete != nil },
                set: { if !$0 { pendingDelete = nil } }
            ),
            titleVisibility: .visible,
            presenting: pendingDelete
        ) { activity in
            Button("Eliminar", role: .destructive) { delete(activity) }
            Button("Cancelar", role: .cancel) {}
        } message: { activity in
            Text("\"\(activity.title)\" se eliminará de forma permanente.")
        }
        .alert(
            "No se pudo eliminar",
            isPresented: Binding(
                get: { deleteError != nil },
                set: { if !$0 { deleteError = nil } }
            )
        ) {
            Button("Aceptar", role: .cancel) {}
        } message: {
            Text(deleteError ?? "")
        }
    }

    private func delete(_ activity: Activity) {
        Task {
            do {
                try await store.delete(activity)
            } catch {
                deleteError = error.localizedDescription
            }
        }
    }
}
