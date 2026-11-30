import Foundation

/// Owns notification-row work and fences every completion to the row lifecycle
/// that started it.
@MainActor
final class NotificationActionOwner {
    enum ActionKind: Hashable {
        case postMutation
        case follow
    }

    private var tasks: [ActionKind: Task<Void, Never>] = [:]
    private var generation: UInt = 0

    func invalidate() {
        generation &+= 1
        tasks.values.forEach { $0.cancel() }
        tasks.removeAll()
    }

    @discardableResult
    func start<Value>(
        _ kind: ActionKind,
        isCurrent: @escaping @MainActor () -> Bool = { true },
        operation: @escaping @MainActor () async throws -> Value,
        onSuccess: @escaping @MainActor (Value) -> Void,
        onFailure: @escaping @MainActor (Error) -> Void,
        onFinish: @escaping @MainActor () -> Void
    ) -> Task<Void, Never> {
        if let task = tasks[kind] {
            return task
        }
        let startedGeneration = generation
        let task = Task { [weak self] in
            guard self?.generation == startedGeneration, isCurrent() else {
                self?.tasks[kind] = nil
                return
            }
            let result: Result<Value, Error>
            do {
                result = try await .success(operation())
            } catch {
                result = .failure(error)
            }
            guard let self, generation == startedGeneration else { return }
            guard !Task.isCancelled else {
                tasks[kind] = nil
                onFinish()
                return
            }
            guard isCurrent() else {
                tasks[kind] = nil
                return
            }
            if case let .failure(error) = result, error is CancellationError {
                tasks[kind] = nil
                onFinish()
                return
            }
            switch result {
            case let .success(value):
                onSuccess(value)
            case let .failure(error):
                onFailure(error)
            }
            guard generation == startedGeneration, isCurrent() else {
                tasks[kind] = nil
                return
            }
            tasks[kind] = nil
            onFinish()
        }
        tasks[kind] = task
        return task
    }
}
