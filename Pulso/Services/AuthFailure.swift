import Foundation

struct AuthFailure: LocalizedError {
    static let authErrorDomain = "FIRAuthErrorDomain"
    static let invalidEmailCode = 17008
    static let userNotFoundCode = 17011

    static let profileWriteFailed = AuthFailure(
        message: "Tu cuenta se creó, pero no se pudo guardar tu perfil. Inicia sesión para completar el registro."
    )

    let code: Int?
    let message: String

    var errorDescription: String? { message }

    init(code: Int? = nil, message: String) {
        self.code = code
        self.message = message
    }

    init(_ error: Error) {
        let nsError = error as NSError
        guard nsError.domain == Self.authErrorDomain else {
            self.init(message: "Ocurrió un error. Revisa tu conexión e intenta de nuevo.")
            return
        }
        let message: String
        switch nsError.code {
        case 17007:
            message = "Ya existe una cuenta con este correo."
        case 17008:
            message = "El correo no es válido."
        case 17026, 17211:
            message = "La contraseña es demasiado débil."
        case 17004, 17009, 17011:
            message = "Correo o contraseña incorrectos."
        case 17005:
            message = "Esta cuenta está deshabilitada."
        case 17010:
            message = "Demasiados intentos. Espera un momento e intenta de nuevo."
        case 17020:
            message = "Sin conexión. Revisa tu internet e intenta de nuevo."
        case 17006:
            message = "El acceso con correo no está habilitado en Firebase."
        default:
            message = "Ocurrió un error. Intenta de nuevo."
        }
        self.init(code: nsError.code, message: message)
    }
}
