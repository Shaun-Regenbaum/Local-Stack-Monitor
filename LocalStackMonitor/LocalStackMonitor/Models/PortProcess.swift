import Foundation

struct PortProcess: Identifiable, Hashable {
    let id = UUID()
    let pid: Int32
    let processName: String
    let port: Int
    let address: String
    let protocol_: String

    var displayName: String {
        processName.isEmpty ? "Unknown" : processName
    }

    var displayAddress: String {
        if address == "*" || address == "0.0.0.0" || address == "[::]" {
            return "all interfaces"
        }
        return address
    }
}

struct GroupedProcess: Identifiable {
    let id = UUID()
    let pid: Int32
    let processName: String
    let ports: [PortProcess]

    var displayName: String {
        processName.isEmpty ? "Unknown (\(pid))" : processName
    }

    var portSummary: String {
        ports.map { String($0.port) }.joined(separator: ", ")
    }
}
