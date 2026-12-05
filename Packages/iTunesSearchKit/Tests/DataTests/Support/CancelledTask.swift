// Runs the operation in a task that is already cancelled when it starts.
func runInCancelledTask<T: Sendable>(_ operation: @escaping @Sendable () async throws -> T) async throws -> T? {
    try await withThrowingTaskGroup(of: T.self) { group in
        // A task added to a cancelled group starts cancelled, so there is no timing involved.
        group.cancelAll()
        group.addTask(operation: operation)
        return try await group.next()
    }
}
