import Foundation

actor DockerService {
    static let shared = DockerService()

    private init() {}

    var isDockerInstalled: Bool {
        get async {
            FileManager.default.fileExists(atPath: "/Applications/Docker.app") ||
            FileManager.default.fileExists(atPath: "/usr/local/bin/docker")
        }
    }

    func isDockerRunning() async -> Bool {
        do {
            let output = try await runCommand("docker", arguments: ["version", "--format", "{{.Server.Version}}"])
            return !output.isEmpty
        } catch {
            return false
        }
    }

    func listContainers() async throws -> [DockerContainer] {
        let output = try await runCommand("docker", arguments: ["ps", "-a", "--format", "{{json .}}"])
        return parseContainers(output)
    }

    func listRunningContainers() async throws -> [DockerContainer] {
        let output = try await runCommand("docker", arguments: ["ps", "--format", "{{json .}}"])
        return parseContainers(output)
    }

    func stopContainer(_ containerId: String) async throws {
        _ = try await runCommand("docker", arguments: ["stop", "-t", "5", containerId])
    }

    func startContainer(_ containerId: String) async throws {
        _ = try await runCommand("docker", arguments: ["start", containerId])
    }

    private func runCommand(_ command: String, arguments: [String]) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
            process.arguments = [command] + arguments

            let pipe = Pipe()
            let errorPipe = Pipe()
            process.standardOutput = pipe
            process.standardError = errorPipe

            do {
                try process.run()
                process.waitUntilExit()

                if process.terminationStatus == 0 {
                    let data = pipe.fileHandleForReading.readDataToEndOfFile()
                    let output = String(data: data, encoding: .utf8) ?? ""
                    continuation.resume(returning: output)
                } else {
                    let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
                    let errorMsg = String(data: errorData, encoding: .utf8) ?? "Unknown error"
                    continuation.resume(throwing: DockerError.commandFailed(errorMsg))
                }
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }

    private func parseContainers(_ output: String) -> [DockerContainer] {
        let lines = output.components(separatedBy: "\n").filter { !$0.isEmpty }
        var containers: [DockerContainer] = []

        let decoder = JSONDecoder()

        for line in lines {
            guard let data = line.data(using: .utf8) else { continue }
            do {
                let container = try decoder.decode(DockerContainer.self, from: data)
                containers.append(container)
            } catch {
                print("Failed to parse container: \(error)")
            }
        }

        return containers
    }
}

enum DockerError: LocalizedError {
    case commandFailed(String)
    case notInstalled
    case notRunning

    var errorDescription: String? {
        switch self {
        case .commandFailed(let msg):
            return "Docker command failed: \(msg)"
        case .notInstalled:
            return "Docker is not installed"
        case .notRunning:
            return "Docker is not running"
        }
    }
}
