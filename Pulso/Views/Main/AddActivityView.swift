import SwiftUI

struct AddActivityView: View {
    @EnvironmentObject private var store: ActivityStore
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var distance = ""
    @State private var minutes = ""
    @State private var date = Date()
    @State private var distanceError: String?
    @State private var minutesError: String?
    @State private var errorMessage: String?
    @State private var isSaving = false

    private var pacePreview: String? {
        guard let km = Validators.parseDecimal(distance), km > 0,
              let mins = Validators.parseMinutes(minutes), mins > 0 else { return nil }
        return Formatters.pace(Double(mins) / km)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Título (opcional)", text: $title, prompt: Text("Carrera"))
                        .textInputAutocapitalization(.sentences)
                        .accessibilityIdentifier("add.title")
                    DatePicker("Fecha", selection: $date, in: ...Date(), displayedComponents: [.date, .hourAndMinute])
                }

                Section {
                    HStack {
                        TextField("Distancia", text: $distance)
                            .keyboardType(.decimalPad)
                            .accessibilityIdentifier("add.distance")
                        Text("km").foregroundStyle(.secondary)
                    }
                    if let distanceError {
                        Text(distanceError)
                            .font(.caption)
                            .foregroundStyle(Color.pulsoError)
                    }
                    HStack {
                        TextField("Duración", text: $minutes)
                            .keyboardType(.numberPad)
                            .accessibilityIdentifier("add.minutes")
                        Text("min").foregroundStyle(.secondary)
                    }
                    if let minutesError {
                        Text(minutesError)
                            .font(.caption)
                            .foregroundStyle(Color.pulsoError)
                    }
                } header: {
                    Text("Datos de la carrera")
                } footer: {
                    if let pacePreview {
                        Text("Ritmo estimado: \(pacePreview) /km")
                    }
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(Color.pulsoError)
                    }
                }
            }
            .navigationTitle("Registrar carrera")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                        .disabled(isSaving)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isSaving {
                        ProgressView()
                    } else {
                        Button("Guardar", action: save)
                            .fontWeight(.bold)
                            .accessibilityIdentifier("add.save")
                    }
                }
            }
            .interactiveDismissDisabled(isSaving)
        }
        .environment(\.locale, Formatters.locale)
    }

    private func save() {
        distanceError = Validators.distance(distance)
        minutesError = Validators.minutes(minutes)
        errorMessage = nil
        guard distanceError == nil, minutesError == nil,
              let km = Validators.parseDecimal(distance),
              let mins = Validators.parseMinutes(minutes) else { return }
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        isSaving = true
        Task {
            do {
                try await store.add(
                    title: cleanTitle.isEmpty ? "Carrera" : cleanTitle,
                    distanceKm: km,
                    durationMinutes: mins,
                    date: date
                )
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
            }
            isSaving = false
        }
    }
}
