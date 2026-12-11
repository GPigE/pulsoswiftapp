import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var auth: AuthService
    @EnvironmentObject private var store: ActivityStore
    @State private var name = ""
    @State private var nameError: String?
    @State private var saveMessage: String?
    @State private var isSaving = false
    @State private var isSendingReset = false
    @State private var resetSent = false
    @State private var errorMessage: String?
    @State private var confirmingSignOut = false

    private var longestRun: Double {
        store.activities.map(\.distanceKm).max() ?? 0
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerCard
                statsRow
                editCard
                accountCard
            }
            .padding(20)
        }
        .background(Color.pulsoSurface.ignoresSafeArea())
        .navigationTitle("Mi perfil")
        .safeAreaInset(edge: .bottom) { AdBannerSlot() }
        .onAppear {
            if name.isEmpty { name = auth.user?.name ?? "" }
        }
        .alert("Revisa tu correo", isPresented: $resetSent) {
            Button("Aceptar", role: .cancel) {}
        } message: {
            Text("Te enviamos un enlace a \(auth.user?.email ?? "tu correo") para cambiar tu contraseña.")
        }
        .confirmationDialog("¿Cerrar sesión?", isPresented: $confirmingSignOut, titleVisibility: .visible) {
            Button("Cerrar sesión", role: .destructive) { auth.signOut() }
            Button("Cancelar", role: .cancel) {}
        }
    }

    private var headerCard: some View {
        VStack(spacing: 10) {
            Text(auth.user?.initials ?? "?")
                .font(.system(size: 30, weight: .black))
                .foregroundStyle(.white)
                .frame(width: 84, height: 84)
                .background(LinearGradient.pulso, in: Circle())
                .accessibilityHidden(true)
            Text(auth.user?.name ?? "")
                .font(.system(size: 22, weight: .black))
                .foregroundStyle(Color.pulsoInk)
                .accessibilityIdentifier("profile.name")
            Text(auth.user?.email ?? "")
                .font(.subheadline)
                .foregroundStyle(Color.pulsoMuted)
            if let createdAt = auth.user?.createdAt {
                Text("Miembro desde \(Formatters.monthYear(createdAt))")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.pulsoPrimary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.pulsoPrimary.opacity(0.12), in: Capsule())
            }
        }
        .frame(maxWidth: .infinity)
        .pulsoCard(padding: 20)
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            StatCard(icon: "figure.run", value: "\(store.activities.count)", label: "Actividades")
            StatCard(icon: "ruler", value: Formatters.km(store.activities.totalKm), label: "Km totales")
            StatCard(icon: "trophy", value: Formatters.km(longestRun), label: "Más larga (km)")
        }
    }

    private var editCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle(text: "Editar perfil")
            PulsoTextField(
                title: "Nombre completo",
                icon: "person",
                text: $name,
                error: nameError,
                contentType: .name,
                capitalization: .words,
                identifier: "profile.nameField"
            )
            if let saveMessage {
                Label(saveMessage, systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.pulsoSuccess)
            }
            PrimaryButton(title: "Guardar cambios", isLoading: isSaving, identifier: "profile.save", action: saveName)
        }
        .pulsoCard()
    }

    private var accountCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(text: "Cuenta")
            if let errorMessage {
                ErrorBanner(message: errorMessage)
            }
            Button(action: sendReset) {
                HStack {
                    Label("Cambiar contraseña", systemImage: "key")
                    Spacer()
                    if isSendingReset {
                        ProgressView()
                    } else {
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Color.pulsoMuted)
                    }
                }
                .font(.body.weight(.semibold))
                .foregroundStyle(Color.pulsoInk)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(isSendingReset)
            Divider()
            Button {
                confirmingSignOut = true
            } label: {
                HStack {
                    Label("Cerrar sesión", systemImage: "rectangle.portrait.and.arrow.right")
                    Spacer()
                }
                .font(.body.weight(.semibold))
                .foregroundStyle(Color.pulsoError)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("profile.signout")
        }
        .pulsoCard()
    }

    private func saveName() {
        nameError = Validators.name(name)
        saveMessage = nil
        errorMessage = nil
        guard nameError == nil else { return }
        isSaving = true
        Task {
            do {
                try await auth.updateName(name)
                saveMessage = "Nombre actualizado."
            } catch {
                nameError = error.localizedDescription
            }
            isSaving = false
        }
    }

    private func sendReset() {
        guard let email = auth.user?.email, !email.isEmpty else { return }
        errorMessage = nil
        isSendingReset = true
        Task {
            do {
                try await auth.sendPasswordReset(email: email)
                resetSent = true
            } catch {
                errorMessage = error.localizedDescription
            }
            isSendingReset = false
        }
    }
}
