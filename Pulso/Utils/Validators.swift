import Foundation

enum Validators {
    static func name(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "Ingresa tu nombre." }
        if trimmed.count < 3 { return "El nombre es demasiado corto." }
        return nil
    }

    static func email(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "Ingresa tu correo electrónico." }
        if trimmed.range(of: #"^[^\s@]+@[^\s@]+\.[^\s@]{2,}$"#, options: .regularExpression) == nil {
            return "El correo no es válido."
        }
        return nil
    }

    static func newPassword(_ value: String) -> String? {
        if value.isEmpty { return "Ingresa una contraseña." }
        if value.count < 8 { return "Debe tener al menos 8 caracteres." }
        let hasLetter = value.rangeOfCharacter(from: .letters) != nil
        let hasDigit = value.rangeOfCharacter(from: .decimalDigits) != nil
        if !hasLetter || !hasDigit { return "Incluye al menos una letra y un número." }
        return nil
    }

    static func requiredPassword(_ value: String) -> String? {
        value.isEmpty ? "Ingresa tu contraseña." : nil
    }

    static func confirmPassword(_ value: String, original: String) -> String? {
        if value.isEmpty { return "Confirma tu contraseña." }
        if value != original { return "Las contraseñas no coinciden." }
        return nil
    }

    static func parseDecimal(_ value: String) -> Double? {
        Double(value.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "."))
    }

    static func parseMinutes(_ value: String) -> Int? {
        Int(value.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    static func distance(_ value: String) -> String? {
        guard let distance = parseDecimal(value), distance.isFinite, distance > 0 else {
            return "Ingresa una distancia válida."
        }
        if distance > 300 { return "La distancia es demasiado grande." }
        return nil
    }

    static func minutes(_ value: String) -> String? {
        guard let minutes = parseMinutes(value), minutes > 0 else {
            return "Ingresa los minutos."
        }
        if minutes > 1440 { return "La duración es demasiado larga." }
        return nil
    }
}
