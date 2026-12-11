import SwiftUI

struct PulsoLogo: View {
    var size: CGFloat = 88

    var body: some View {
        Circle()
            .fill(LinearGradient.pulso)
            .frame(width: size, height: size)
            .overlay(
                Image(systemName: "figure.run")
                    .font(.system(size: size * 0.48, weight: .bold))
                    .foregroundStyle(.white)
            )
            .shadow(color: Color.pulsoPrimary.opacity(0.35), radius: size * 0.18, y: size * 0.1)
            .accessibilityElement()
            .accessibilityLabel("Logo de Pulso")
    }
}

struct StatCard: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(Color.pulsoPrimary)
                .font(.system(size: 18, weight: .semibold))
            Text(value)
                .font(.system(size: 22, weight: .black))
                .foregroundStyle(Color.pulsoInk)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(.caption)
                .foregroundStyle(Color.pulsoMuted)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .pulsoCard(padding: 14)
        .accessibilityElement(children: .combine)
    }
}

struct ActivityRowContent: View {
    let activity: Activity

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.pulsoPrimary.opacity(0.12))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: "figure.run")
                        .foregroundStyle(Color.pulsoPrimary)
                )
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(activity.title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color.pulsoInk)
                    .lineLimit(1)
                Text("\(Formatters.relativeDay(activity.date)) · \(Formatters.duration(activity.durationMinutes)) · \(Formatters.pace(activity.paceMinPerKm))/km")
                    .font(.footnote)
                    .foregroundStyle(Color.pulsoMuted)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            Text("\(Formatters.km(activity.distanceKm)) km")
                .font(.system(size: 16, weight: .heavy))
                .foregroundStyle(Color.pulsoInk)
        }
        .accessibilityElement(children: .combine)
    }
}

struct MetricTile: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.pulsoMuted)
            Text(value)
                .font(.system(size: 24, weight: .black))
                .foregroundStyle(Color.pulsoInk)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .pulsoCard()
        .accessibilityElement(children: .combine)
    }
}
