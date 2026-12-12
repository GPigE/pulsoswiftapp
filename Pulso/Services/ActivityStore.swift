import FirebaseFirestore
import Foundation

@MainActor
final class ActivityStore: ObservableObject {
    @Published private(set) var activities: [Activity] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    private var uid: String?
    private var attempts = 0
    private let maxRetries = 3

    func bind(to uid: String?) {
        guard uid != self.uid else { return }
        stop()
        guard let uid else { return }
        self.uid = uid
        attempts = 0
        isLoading = true
        startListening(uid)
    }

    func retry() {
        guard let uid else { return }
        listener?.remove()
        listener = nil
        attempts = 0
        errorMessage = nil
        isLoading = true
        startListening(uid)
    }

    func add(title: String, distanceKm: Double, durationMinutes: Int, date: Date) async throws {
        guard let uid else { throw ActivityError.notSignedIn }
        let ref = collection(uid).document()
        let data: [String: Any] = [
            "title": title,
            "distanceKm": distanceKm,
            "durationMinutes": durationMinutes,
            "date": Timestamp(date: date),
            "createdAt": FieldValue.serverTimestamp()
        ]
        do {
            try await writeAllowingQueue { try await ref.setData(data) }
        } catch {
            print("No se pudo guardar la actividad: \(error.localizedDescription)")
            throw ActivityError.saveFailed
        }
    }

    func delete(_ activity: Activity) async throws {
        guard let uid else { throw ActivityError.notSignedIn }
        let ref = collection(uid).document(activity.id)
        do {
            try await writeAllowingQueue { try await ref.delete() }
        } catch {
            print("No se pudo eliminar la actividad: \(error.localizedDescription)")
            throw ActivityError.deleteFailed
        }
    }

    private func stop() {
        listener?.remove()
        listener = nil
        uid = nil
        activities = []
        isLoading = false
        errorMessage = nil
    }

    private func collection(_ uid: String) -> CollectionReference {
        db.collection("users").document(uid).collection("activities")
    }

    private func startListening(_ uid: String) {
        listener = collection(uid)
            .order(by: "date", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                let items = snapshot?.documents.map(Activity.init(document:))
                let description = error?.localizedDescription
                Task { @MainActor in
                    self?.apply(items: items, errorDescription: description, uid: uid)
                }
            }
    }

    private func apply(items: [Activity]?, errorDescription: String?, uid: String) {
        guard uid == self.uid else { return }
        if let items {
            attempts = 0
            activities = items
            errorMessage = nil
            isLoading = false
            return
        }
        print("No se pudieron leer las actividades: \(errorDescription ?? "error desconocido")")
        listener?.remove()
        listener = nil
        attempts += 1
        if attempts <= maxRetries {
            let delay = Double(attempts) * 0.8
            Task { [weak self] in
                try? await Task.sleep(for: .seconds(delay))
                guard let self, self.uid == uid, self.listener == nil, self.errorMessage == nil else { return }
                self.startListening(uid)
            }
            return
        }
        isLoading = false
        errorMessage = "No se pudieron cargar tus actividades."
    }
}

enum ActivityError: LocalizedError {
    case notSignedIn
    case saveFailed
    case deleteFailed

    var errorDescription: String? {
        switch self {
        case .notSignedIn: "Tu sesión expiró. Vuelve a iniciar sesión."
        case .saveFailed: "No se pudo guardar la actividad. Intenta de nuevo."
        case .deleteFailed: "No se pudo eliminar la actividad. Intenta de nuevo."
        }
    }
}

extension Activity {
    init(document: QueryDocumentSnapshot) {
        let data = document.data()
        let storedTitle = (data["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        self.init(
            id: document.documentID,
            title: storedTitle.isEmpty ? "Carrera" : storedTitle,
            distanceKm: (data["distanceKm"] as? NSNumber)?.doubleValue ?? 0,
            durationMinutes: (data["durationMinutes"] as? NSNumber)?.intValue ?? 0,
            date: (data["date"] as? Timestamp)?.dateValue() ?? Date()
        )
    }
}
