import FirebaseAuth
import FirebaseFirestore
import Foundation

@MainActor
final class AuthService: ObservableObject {
    @Published private(set) var user: AppUser?
    @Published private(set) var isRestoring = true

    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    private var listenerHandle: AuthStateDidChangeListenerHandle?
    private var suppressListener = false

    init() {
        listenerHandle = auth.addStateDidChangeListener { [weak self] _, firebaseUser in
            Task { @MainActor in
                await self?.handleAuthChange(firebaseUser)
            }
        }
    }

    func register(name: String, email: String, password: String) async throws {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        suppressListener = true
        defer { suppressListener = false }

        let result: AuthDataResult
        do {
            result = try await auth.createUser(withEmail: cleanEmail, password: password)
        } catch {
            throw AuthFailure(error)
        }

        let firebaseUser = result.user
        let change = firebaseUser.createProfileChangeRequest()
        change.displayName = cleanName
        do {
            try await withTimeout(seconds: 10) { try await change.commitChanges() }
        } catch {
            print("No se pudo guardar el nombre en Authentication: \(error.localizedDescription)")
        }

        let ref = profileRef(firebaseUser.uid)
        let profile: [String: Any] = [
            "uid": firebaseUser.uid,
            "name": cleanName,
            "email": firebaseUser.email ?? cleanEmail,
            "createdAt": FieldValue.serverTimestamp()
        ]
        do {
            try await writeAllowingQueue { try await ref.setData(profile) }
        } catch {
            print("No se pudo guardar el perfil: \(error.localizedDescription)")
            try? auth.signOut()
            user = nil
            throw AuthFailure.profileWriteFailed
        }

        user = AppUser(
            uid: firebaseUser.uid,
            name: cleanName,
            email: firebaseUser.email ?? cleanEmail,
            createdAt: Date()
        )
    }

    func signIn(email: String, password: String) async throws {
        suppressListener = true
        defer { suppressListener = false }

        let result: AuthDataResult
        do {
            result = try await auth.signIn(
                withEmail: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password
            )
        } catch {
            throw AuthFailure(error)
        }
        user = await resolveProfile(for: result.user)
    }

    func sendPasswordReset(email: String) async throws {
        do {
            try await auth.sendPasswordReset(withEmail: email.trimmingCharacters(in: .whitespacesAndNewlines))
        } catch {
            throw AuthFailure(error)
        }
    }

    func updateName(_ name: String) async throws {
        guard let current = user else { return }
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let ref = profileRef(current.uid)
        do {
            try await writeAllowingQueue { try await ref.setData(["name": cleanName], merge: true) }
        } catch {
            throw AuthFailure(message: "No se pudo guardar el nombre. Intenta de nuevo.")
        }
        if let firebaseUser = auth.currentUser {
            let change = firebaseUser.createProfileChangeRequest()
            change.displayName = cleanName
            try? await withTimeout(seconds: 10) { try await change.commitChanges() }
        }
        user = AppUser(uid: current.uid, name: cleanName, email: current.email, createdAt: current.createdAt)
    }

    func signOut() {
        do {
            try auth.signOut()
        } catch {
            print("No se pudo cerrar sesión: \(error.localizedDescription)")
        }
        user = nil
    }

    private func handleAuthChange(_ firebaseUser: User?) async {
        defer { isRestoring = false }
        guard !suppressListener else { return }
        guard let firebaseUser else {
            user = nil
            return
        }
        guard auth.currentUser?.uid == firebaseUser.uid, user?.uid != firebaseUser.uid else { return }
        let profile = await resolveProfile(for: firebaseUser)
        guard auth.currentUser?.uid == firebaseUser.uid else { return }
        user = profile
    }

    private func profileRef(_ uid: String) -> DocumentReference {
        db.collection("users").document(uid)
    }

    private func resolveProfile(for firebaseUser: User) async -> AppUser {
        let ref = profileRef(firebaseUser.uid)
        do {
            let snapshot = try await withTimeout(seconds: 12) { try await ref.getDocument() }
            if let data = snapshot.data() {
                let storedName = (data["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                return AppUser(
                    uid: firebaseUser.uid,
                    name: storedName.isEmpty ? fallbackName(for: firebaseUser) : storedName,
                    email: data["email"] as? String ?? firebaseUser.email ?? "",
                    createdAt: (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
                )
            }
            let name = fallbackName(for: firebaseUser)
            let profile: [String: Any] = [
                "uid": firebaseUser.uid,
                "name": name,
                "email": firebaseUser.email ?? "",
                "createdAt": FieldValue.serverTimestamp()
            ]
            try await writeAllowingQueue { try await ref.setData(profile) }
            return AppUser(uid: firebaseUser.uid, name: name, email: firebaseUser.email ?? "", createdAt: Date())
        } catch {
            print("No se pudo leer o crear el perfil: \(error.localizedDescription)")
            return AppUser(
                uid: firebaseUser.uid,
                name: fallbackName(for: firebaseUser),
                email: firebaseUser.email ?? "",
                createdAt: Date()
            )
        }
    }

    private func fallbackName(for firebaseUser: User) -> String {
        if let displayName = firebaseUser.displayName?.trimmingCharacters(in: .whitespacesAndNewlines),
           !displayName.isEmpty {
            return displayName
        }
        let email = firebaseUser.email ?? ""
        return email.split(separator: "@").first.map(String.init) ?? "Corredor"
    }
}
