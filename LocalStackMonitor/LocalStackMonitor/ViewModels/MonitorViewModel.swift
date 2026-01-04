import Foundation
import SwiftUI

@MainActor
class MonitorViewModel: ObservableObject {
    @Published var portProcesses: [PortProcess] = []
    @Published var groupedProcesses: [GroupedProcess] = []
    @Published var dockerContainers: [DockerContainer] = []
    @Published var isLoading = false
    @Published var isDockerAvailable = false
    @Published var errorMessage: String?

    @Published var showingKillConfirmation = false
    @Published var processToKill: GroupedProcess?

    @Published var showingStopConfirmation = false
    @Published var containerToStop: DockerContainer?

    var totalCount: Int {
        groupedProcesses.count + dockerContainers.filter { $0.isRunning }.count
    }

    func refresh() async {
        isLoading = true
        errorMessage = nil

        async let portsTask = loadPorts()
        async let dockerTask = loadDocker()

        await portsTask
        await dockerTask

        isLoading = false
    }

    private func loadPorts() async {
        do {
            let processes = try await PortScanner.shared.scanListeningPorts()
            portProcesses = processes
            groupedProcesses = groupByProcess(processes)
        } catch {
            print("Failed to scan ports: \(error)")
        }
    }

    private func loadDocker() async {
        isDockerAvailable = await DockerService.shared.isDockerRunning()

        guard isDockerAvailable else {
            dockerContainers = []
            return
        }

        do {
            dockerContainers = try await DockerService.shared.listContainers()
        } catch {
            print("Failed to list containers: \(error)")
            dockerContainers = []
        }
    }

    private func groupByProcess(_ processes: [PortProcess]) -> [GroupedProcess] {
        let grouped = Dictionary(grouping: processes) { $0.pid }
        return grouped.map { pid, ports in
            GroupedProcess(
                pid: pid,
                processName: ports.first?.processName ?? "Unknown",
                ports: ports.sorted { $0.port < $1.port }
            )
        }.sorted { $0.processName.lowercased() < $1.processName.lowercased() }
    }

    func confirmKillProcess(_ process: GroupedProcess) {
        processToKill = process
        showingKillConfirmation = true
    }

    func killConfirmedProcess() async {
        guard let process = processToKill else { return }

        let success = await ProcessManager.shared.killProcessGracefully(pid: process.pid)
        if success {
            await refresh()
        } else {
            errorMessage = "Failed to kill process \(process.displayName)"
        }

        processToKill = nil
        showingKillConfirmation = false
    }

    func confirmStopContainer(_ container: DockerContainer) {
        containerToStop = container
        showingStopConfirmation = true
    }

    func stopConfirmedContainer() async {
        guard let container = containerToStop else { return }

        do {
            try await ProcessManager.shared.stopDockerContainer(container.containerId)
            await refresh()
        } catch {
            errorMessage = "Failed to stop container: \(error.localizedDescription)"
        }

        containerToStop = nil
        showingStopConfirmation = false
    }

    func startContainer(_ container: DockerContainer) async {
        do {
            try await ProcessManager.shared.startDockerContainer(container.containerId)
            await refresh()
        } catch {
            errorMessage = "Failed to start container: \(error.localizedDescription)"
        }
    }

    func cancelKill() {
        processToKill = nil
        showingKillConfirmation = false
    }

    func cancelStop() {
        containerToStop = nil
        showingStopConfirmation = false
    }
}
