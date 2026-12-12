import SwiftUI

struct RegisterView: View {
    @EnvironmentObject private var auth: AuthService
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmation = ""
    @State private var nameError: String?
    @State private var emailError: String?
    @State private var passwordError: String?
    @State private var confirmationError: String?
    @State private var errorMessage: String?
    @State private var isLoading = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                AuthHeader(title: "Crea tu cuenta", subtitle: "Empieza hoy.")
                    .padding(.bottom, 28)

                if let errorMessage {
                    ErrorBanner(message: errorMessage)
                        .padding(.bottom, 16)
                }

                VStack(spacing: 14) {
                    PulsoTextField(
                        title: "Nombre completo",
                        icon: "person",
                        text: $name,
                        error: nameError,
                        contentType: .name,
                        capitalization: .words,
                        identifier: "register.name"
                    )
                    PulsoTextField(
                        title: "Correo electrónico",
                        icon: "envelope",
                        text: $email,
                        error: emailError,
                        keyboard: .emailAddress,
                        contentType: .emailAddress,
                        identifier: "register.email"
                    )
                    PulsoSecureField(
                        title: "Contraseña",
                        text: $password,
                        error: passwordError,
                        helper: "Mínimo 8 caracteres, con letras y números.",
                        identifier: "register.password"
                    )
                    PulsoSecureField(
                        title: "Confirmar contraseña",
                        text: $confirmation,
                        error: confirmationError,
                        identifier: "register.confirm"
                    )
                    .submitLabel(.join)
                    .onSubmit(submit)
                }
                .padding(.bottom, 24)
                .onChange(of: name) { nameError = nil }
                .onChange(of: email) { emailError = nil }
                .onChange(of: password) {
                    passwordError = nil
                    confirmationError = nil
                }
                .onChange(of: confirmation) { confirmationError = nil }

                PrimaryButton(title: "Crear cuenta", isLoading: isLoading, identifier: "register.submit", action: submit)

                HStack(spacing: 4) {
                    Text("¿Ya tienes cuenta?")
                        .foregroundStyle(Color.pulsoMuted)
                    Button("Inicia sesión") { dismiss() }
                        .fontWeight(.heavy)
                        .accessibilityIdentifier("register.login")
                }
                .font(.subheadline)
                .frame(maxWidth: .infinity)
                .padding(.top, 24)
            }
            .padding(24)
            .frame(maxWidth: 460)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color.pulsoSurface.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .disabled(isLoading)
    }

    private func submit() {
        nameError = Validators.name(name)
        emailError = Validators.email(email)
        passwordError = Validators.newPassword(password)
        confirmationError = Validators.confirmPassword(confirmation, original: password)
        errorMessage = nil
        guard nameError == nil, emailError == nil, passwordError == nil, confirmationError == nil else { return }
        isLoading = true
        Task {
            do {
                try await auth.register(name: name, email: email, password: password)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}
