import SwiftUI

struct SplashView: View {
    @State private var appeared = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.pulsoNightLight, .pulsoNight],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()
                PulsoLogo(size: 112)
                    .scaleEffect(appeared ? 1 : 0.4)
                    .opacity(appeared ? 1 : 0)
                VStack(spacing: 6) {
                    Text("Pulso")
                        .font(.system(size: 46, weight: .black))
                        .foregroundStyle(.white)
                    Text("Corre a tu ritmo")
                        .font(.callout)
                        .foregroundStyle(.white.opacity(0.7))
                }
                .padding(.top, 28)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 12)
                Spacer()
                ProgressView()
                    .tint(.pulsoPrimary)
                    .controlSize(.large)
                    .opacity(appeared ? 1 : 0)
                    .padding(.bottom, 48)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Pulso, cargando")
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.65)) {
                appeared = true
            }
        }
    }
}
