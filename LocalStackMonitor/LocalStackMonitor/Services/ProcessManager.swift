import Foundation
import Darwin

actor ProcessManager {
    static let shared = ProcessManager()

    private init() {}

    func killProcess(pid: Int32, force: Bool = false) async -> Bool {
        let signal: Int32 = force ? SIGKILL : SIGTERM
        let result = Darwin.kill(pid, signal)
        return result == 0
    }

    func killProcessGracefully(pid: Int32, timeout: TimeInterval = 3.0) async -> Bool {
        if await killProcess(pid: pid, force: false) {
            try? await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))

            if await isProcessRunning(pid: pid) {
                return await killProcess(pid: pid, force: true)
            }
            return true
        }
        return false
    }

    func isProcessRunning(pid: Int32) async -> Bool {
        Darwin.kill(pid, 0) == 0
    }

    func stopDockerContainer(_ containerId: String) async throws {
        try await DockerService.shared.stopContainer(containerId)
    }

    func startDockerContainer(_ containerId: String) async throws {
        try await DockerService.shared.startContainer(containerId)
    }
}
