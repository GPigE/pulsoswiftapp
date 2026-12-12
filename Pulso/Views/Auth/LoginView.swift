import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var auth: AuthService
    @State private var email = ""
    @State private var password = ""
    @State private var emailError: String?
    @State private var passwordError: String?
    @State private var errorMessage: String?
    @State private var isLoading = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PulsoLogo(size: 64)
                    .padding(.bottom, 28)
                AuthHeader(
                    title: "Bienvenido de nuevo",
                    subtitle: "Inicia sesión para seguir sumando kilómetros."
                )
                .padding(.bottom, 28)

                if let errorMessage {
                    ErrorBanner(message: errorMessage)
                        .padding(.bottom, 16)
                }

                VStack(spacing: 14) {
                    PulsoTextField(
                        title: "Correo electrónico",
                        icon: "envelope",
                        text: $email,
                        error: emailError,
                        keyboard: .emailAddress,
                        contentType: .emailAddress,
                        identifier: "login.email"
                    )
                    .submitLabel(.next)
                    PulsoSecureField(
                        title: "Contraseña",
                        text: $password,
                        error: passwordError,
                        identifier: "login.password"
                    )
                    .submitLabel(.go)
                    .onSubmit(submit)
                }
                .onChange(of: email) { emailError = nil }
                .onChange(of: password) { passwordError = nil }

                HStack {
                    Spacer()
                    NavigationLink {
                        ForgotPasswordView(initialEmail: email)
                    } label: {
                        Text("¿Olvidaste tu contraseña?")
                            .font(.subheadline.weight(.semibold))
                    }
                    .accessibilityIdentifier("login.forgot")
                }
                .padding(.vertical, 12)

                PrimaryButton(title: "Iniciar sesión", isLoading: isLoading, identifier: "login.submit", action: submit)

                HStack(spacing: 4) {
                    Text("¿No tienes cuenta?")
                        .foregroundStyle(Color.pulsoMuted)
                    NavigationLink {
                        RegisterView()
                    } label: {
                        Text("Crear cuenta")
                            .fontWeight(.heavy)
                    }
                    .accessibilityIdentifier("login.register")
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
        .toolbar(.hidden, for: .navigationBar)
        .disabled(isLoading)
    }

    private func submit() {
        emailError = Validators.email(email)
        passwordError = Validators.requiredPassword(password)
        errorMessage = nil
        guard emailError == nil, passwordError == nil else { return }
        isLoading = true
        Task {
            do {
                try await auth.signIn(email: email, password: password)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}
