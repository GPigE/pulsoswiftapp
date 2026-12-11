import SwiftUI

struct ForgotPasswordView: View {
    @EnvironmentObject private var auth: AuthService
    @Environment(\.dismiss) private var dismiss
    @State private var email: String
    @State private var emailError: String?
    @State private var errorMessage: String?
    @State private var isLoading = false
    @State private var sent = false

    init(initialEmail: String = "") {
        _email = State(initialValue: initialEmail)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if sent {
                    sentContent
                } else {
                    formContent
                }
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

    private var formContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            AuthHeader(title: "Recuperar acceso", subtitle: "Ingresa tu correo para recibir un enlace.")
                .padding(.bottom, 28)
            if let errorMessage {
                ErrorBanner(message: errorMessage)
                    .padding(.bottom, 16)
            }
            PulsoTextField(
                title: "Correo electrónico",
                icon: "envelope",
                text: $email,
                error: emailError,
                keyboard: .emailAddress,
                contentType: .emailAddress,
                identifier: "forgot.email"
            )
            .submitLabel(.send)
            .onSubmit(submit)
            .padding(.bottom, 24)
            PrimaryButton(title: "Enviar enlace", isLoading: isLoading, identifier: "forgot.submit", action: submit)
        }
    }

    private var sentContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            Circle()
                .fill(Color.pulsoSuccess.opacity(0.12))
                .frame(width: 64, height: 64)
                .overlay(
                    Image(systemName: "envelope.badge")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(Color.pulsoSuccess)
                )
                .accessibilityHidden(true)
                .padding(.bottom, 24)
            AuthHeader(
                title: "Revisa tu correo",
                subtitle: "Si el correo corresponde a una cuenta, recibirás un enlace para restablecer tu contraseña. Revisa también la carpeta de spam."
            )
            .padding(.bottom, 28)
            PrimaryButton(title: "Volver a iniciar sesión", identifier: "forgot.back") { dismiss() }
            Button("Usar otro correo") { sent = false }
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.top, 16)
        }
    }

    private func submit() {
        emailError = Validators.email(email)
        errorMessage = nil
        guard emailError == nil else { return }
        isLoading = true
        Task {
            do {
                try await auth.sendPasswordReset(email: email)
                sent = true
            } catch let failure as AuthFailure {
                if failure.code == AuthFailure.userNotFoundCode {
                    sent = true
                } else if failure.code == AuthFailure.invalidEmailCode {
                    emailError = failure.message
                } else {
                    errorMessage = failure.message
                }
            } catch {
                errorMessage = "No se pudo enviar el enlace. Intenta de nuevo."
            }
            isLoading = false
        }
    }
}
