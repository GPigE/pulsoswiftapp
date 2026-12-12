import SwiftUI

struct PulsoTextField: View {
    let title: String
    let icon: String
    @Binding var text: String
    var error: String?
    var helper: String?
    var keyboard: UIKeyboardType = .default
    var contentType: UITextContentType?
    var capitalization: TextInputAutocapitalization = .never
    var identifier: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundStyle(Color.pulsoMuted)
                    .frame(width: 22)
                    .accessibilityHidden(true)
                TextField(title, text: $text)
                    .keyboardType(keyboard)
                    .textContentType(contentType)
                    .textInputAutocapitalization(capitalization)
                    .autocorrectionDisabled()
                    .accessibilityIdentifier(identifier)
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 54)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(error == nil ? Color.pulsoBorder : Color.pulsoError, lineWidth: error == nil ? 1 : 1.5)
            )
            FieldMessage(error: error, helper: helper)
        }
    }
}

struct PulsoSecureField: View {
    let title: String
    @Binding var text: String
    var error: String?
    var helper: String?
    var contentType: UITextContentType?
    var identifier: String = ""
    @State private var revealed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                Image(systemName: "lock")
                    .foregroundStyle(Color.pulsoMuted)
                    .frame(width: 22)
                    .accessibilityHidden(true)
                Group {
                    if revealed {
                        TextField(title, text: $text)
                    } else {
                        SecureField(title, text: $text)
                    }
                }
                .textContentType(contentType)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .accessibilityIdentifier(identifier)
                Button {
                    revealed.toggle()
                } label: {
                    Image(systemName: revealed ? "eye.slash" : "eye")
                        .foregroundStyle(Color.pulsoMuted)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(revealed ? "Ocultar contraseña" : "Mostrar contraseña")
                .accessibilityIdentifier(identifier.isEmpty ? "" : "\(identifier).toggle")
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 54)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(error == nil ? Color.pulsoBorder : Color.pulsoError, lineWidth: error == nil ? 1 : 1.5)
            )
            FieldMessage(error: error, helper: helper)
        }
    }
}

private struct FieldMessage: View {
    let error: String?
    let helper: String?

    var body: some View {
        if let error {
            Text(error)
                .font(.caption)
                .foregroundStyle(Color.pulsoError)
                .padding(.leading, 4)
        } else if let helper {
            Text(helper)
                .font(.caption)
                .foregroundStyle(Color.pulsoMuted)
                .padding(.leading, 4)
        }
    }
}

struct PrimaryButton: View {
    let title: String
    var isLoading = false
    var identifier: String = ""
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title.uppercased())
                    .font(.system(size: 15, weight: .heavy))
                    .tracking(1.1)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(.white)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(
                Color.pulsoPrimary.opacity(isLoading ? 0.6 : 1),
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
        .accessibilityIdentifier(identifier)
    }
}

struct ErrorBanner: View {
    let message: String
    var retryTitle: String?
    var onRetry: (() -> Void)?

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(Color.pulsoError)
            Text(message)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.pulsoError)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let retryTitle, let onRetry {
                Button(retryTitle, action: onRetry)
                    .font(.subheadline.weight(.bold))
            }
        }
        .padding(12)
        .background(Color.pulsoError.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.pulsoError.opacity(0.3))
        )
        .accessibilityElement(children: .combine)
    }
}

struct AuthHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 30, weight: .black))
                .foregroundStyle(Color.pulsoInk)
                .accessibilityAddTraits(.isHeader)
            Text(subtitle)
                .font(.body)
                .foregroundStyle(Color.pulsoMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct SectionTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 18, weight: .heavy))
            .foregroundStyle(Color.pulsoInk)
            .accessibilityAddTraits(.isHeader)
    }
}
