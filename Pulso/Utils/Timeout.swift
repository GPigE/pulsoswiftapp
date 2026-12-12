import Foundation

struct OperationTimedOut: Error {}

private final class ResumeOnce<T>: @unchecked Sendable {
    private let lock = NSLock()
    private var resumed = false

    func resume(_ continuation: CheckedContinuation<T, Error>, with result: Result<T, Error>) {
        lock.lock()
        defer { lock.unlock() }
        guard !resumed else { return }
        resumed = true
        continuation.resume(with: result)
    }
}

func withTimeout<T>(seconds: Double, operation: @escaping () async throws -> T) async throws -> T {
    try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<T, Error>) in
        let gate = ResumeOnce<T>()
        Task {
            do {
                let value = try await operation()
                gate.resume(continuation, with: .success(value))
            } catch {
                gate.resume(continuation, with: .failure(error))
            }
        }
        Task {
            try? await Task.sleep(for: .seconds(seconds))
            gate.resume(continuation, with: .failure(OperationTimedOut()))
        }
    }
}

func writeAllowingQueue(seconds: Double = 10, operation: @escaping () async throws -> Void) async throws {
    do {
        try await withTimeout(seconds: seconds, operation: operation)
    } catch is OperationTimedOut {
        print("La escritura quedó en cola; Firestore la sincronizará al recuperar la conexión.")
    }
}
