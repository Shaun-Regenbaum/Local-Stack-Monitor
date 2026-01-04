import Foundation

actor PortScanner {
    static let shared = PortScanner()

    private init() {}

    func scanListeningPorts() async throws -> [PortProcess] {
        let output = try await runCommand("/usr/sbin/lsof", arguments: ["-iTCP", "-sTCP:LISTEN", "-P", "-n"])
        return parseOutput(output)
    }

    private func runCommand(_ path: String, arguments: [String]) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: path)
            process.arguments = arguments

            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = FileHandle.nullDevice

            do {
                try process.run()
                process.waitUntilExit()

                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let output = String(data: data, encoding: .utf8) ?? ""
                continuation.resume(returning: output)
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }

    private func parseOutput(_ output: String) -> [PortProcess] {
        var processes: [PortProcess] = []
        let lines = output.components(separatedBy: "\n")

        for line in lines.dropFirst() {
            guard !line.isEmpty else { continue }

            let components = line.split(separator: " ", omittingEmptySubsequences: true)
            guard components.count >= 9 else { continue }

            let processName = String(components[0])
            guard let pid = Int32(components[1]) else { continue }

            let nameColumn = String(components[8])
            guard let portInfo = parseNameColumn(nameColumn) else { continue }

            let process = PortProcess(
                pid: pid,
                processName: processName,
                port: portInfo.port,
                address: portInfo.address,
                protocol_: "TCP"
            )
            processes.append(process)
        }

        return processes
    }

    private func parseNameColumn(_ name: String) -> (address: String, port: Int)? {
        let parts = name.components(separatedBy: ":")
        guard parts.count >= 2 else { return nil }

        let portString = parts.last ?? ""
        guard let port = Int(portString) else { return nil }

        let address = parts.dropLast().joined(separator: ":")
        return (address, port)
    }
}
