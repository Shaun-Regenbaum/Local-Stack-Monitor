import Foundation

struct DockerContainer: Identifiable, Codable {
    var id: String { containerId }

    let containerId: String
    let image: String
    let command: String
    let createdAt: String
    let status: String
    let ports: String
    let names: String

    enum CodingKeys: String, CodingKey {
        case containerId = "ID"
        case image = "Image"
        case command = "Command"
        case createdAt = "CreatedAt"
        case status = "Status"
        case ports = "Ports"
        case names = "Names"
    }

    var displayName: String {
        names.isEmpty ? containerId.prefix(12).description : names
    }

    var isRunning: Bool {
        status.lowercased().contains("up")
    }

    var statusIcon: String {
        if isRunning {
            return "circle.fill"
        } else if status.lowercased().contains("exited") {
            return "circle"
        } else {
            return "circle.dotted"
        }
    }

    var portList: [String] {
        guard !ports.isEmpty else { return [] }
        return ports.components(separatedBy: ", ")
    }
}
