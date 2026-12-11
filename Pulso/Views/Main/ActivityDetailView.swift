import SwiftUI

struct ActivityDetailView: View {
    @EnvironmentObject private var store: ActivityStore
    @Environment(\.dismiss) private var dismiss
    let activity: Activity
    @State private var confirmingDelete = false
    @State private var isDeleting = false
    @State private var errorMessage: String?

    private var current: Activity {
        store.activities.first { $0.id == activity.id } ?? activity
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                hero
                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                    spacing: 12
                ) {
                    MetricTile(icon: "ruler", title: "Distancia", value: "\(Formatters.km(current.distanceKm)) km")
                    MetricTile(icon: "timer", title: "Duración", value: Formatters.duration(current.durationMinutes))
                    MetricTile(icon: "speedometer", title: "Ritmo", value: "\(Formatters.pace(current.paceMinPerKm)) /km")
                    MetricTile(icon: "hare", title: "Velocidad media", value: Formatters.speed(current.speedKmh))
                }
                if let errorMessage {
                    ErrorBanner(message: errorMessage)
                }
                Button(role: .destructive) {
                    confirmingDelete = true
                } label: {
                    HStack {
                        if isDeleting {
                            ProgressView()
                        } else {
                            Label("Eliminar actividad", systemImage: "trash")
                        }
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 50)
                }
                .buttonStyle(.bordered)
                .tint(.pulsoError)
                .disabled(isDeleting)
                .accessibilityIdentifier("detail.delete")
            }
            .padding(20)
        }
        .background(Color.pulsoSurface.ignoresSafeArea())
        .navigationTitle("Detalle")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) { AdBannerSlot() }
        .confirmationDialog("¿Eliminar esta actividad?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Eliminar", role: .destructive) { delete() }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Esta acción no se puede deshacer.")
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: "figure.run")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(Color.white.opacity(0.2), in: Circle())
                .accessibilityHidden(true)
            Text(current.title)
                .font(.system(size: 28, weight: .black))
                .foregroundStyle(.white)
                .accessibilityIdentifier("detail.title")
            Text(Formatters.longDate(current.date))
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(LinearGradient.pulso, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func delete() {
        isDeleting = true
        errorMessage = nil
        Task {
            do {
                try await store.delete(current)
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
            }
            isDeleting = false
        }
    }
}
