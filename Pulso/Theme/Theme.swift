import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }

    static let pulsoPrimary = Color(hex: 0xFF5A36)
    static let pulsoPrimaryLight = Color(hex: 0xFF8A3D)
    static let pulsoNight = Color(hex: 0x14121F)
    static let pulsoNightLight = Color(hex: 0x221C35)
    static let pulsoInk = Color(hex: 0x1B1A24)
    static let pulsoMuted = Color(hex: 0x6E6B7B)
    static let pulsoSurface = Color(hex: 0xF6F4F1)
    static let pulsoBorder = Color(hex: 0xE4E1DC)
    static let pulsoError = Color(hex: 0xD93A3A)
    static let pulsoSuccess = Color(hex: 0x1F9D6B)
}

extension LinearGradient {
    static var pulso: LinearGradient {
        LinearGradient(
            colors: [.pulsoPrimary, .pulsoPrimaryLight],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct PulsoCard: ViewModifier {
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color.pulsoBorder)
            )
    }
}

extension View {
    func pulsoCard(padding: CGFloat = 16) -> some View {
        modifier(PulsoCard(padding: padding))
    }
}
