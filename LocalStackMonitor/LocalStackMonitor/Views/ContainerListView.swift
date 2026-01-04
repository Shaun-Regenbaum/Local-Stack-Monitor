import SwiftUI

struct ContainerListView: View {
    @EnvironmentObject var viewModel: MonitorViewModel

    var body: some View {
        VStack(spacing: 12) {
            if !viewModel.isDockerAvailable {
                EmptyStateView(
                    icon: "shippingbox.slash",
                    title: "Docker not available",
                    subtitle: "Docker is not installed or not running"
                )
            } else if viewModel.dockerContainers.isEmpty {
                EmptyStateView(
                    icon: "shippingbox",
                    title: "No containers",
                    subtitle: "No Docker containers found"
                )
            } else {
                ForEach(viewModel.dockerContainers) { container in
                    ContainerRowView(container: container)
                }
            }
        }
    }
}

struct ContainerRowView: View {
    @EnvironmentObject var viewModel: MonitorViewModel
    let container: DockerContainer
    @State private var isHovered = false

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: container.statusIcon)
                .font(.system(size: 10))
                .foregroundColor(container.isRunning ? Color(hex: "10B981") : Color(hex: "94A3B8"))
                .frame(width: 8)
                .padding(.top, 5)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(container.displayName)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color(hex: "0F172A"))

                    Text(container.containerId.prefix(12))
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundColor(Color(hex: "94A3B8"))
                }

                Text(container.image)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(Color(hex: "475569"))
                    .lineLimit(1)

                HStack(spacing: 8) {
                    StatusBadge(status: container.status)

                    if !container.portList.isEmpty {
                        ForEach(container.portList.prefix(3), id: \.self) { port in
                            Text(port)
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(Color(hex: "0D9488"))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color(hex: "CCFBF1"))
                                .cornerRadius(3)
                        }

                        if container.portList.count > 3 {
                            Text("+\(container.portList.count - 3)")
                                .font(.system(size: 10))
                                .foregroundColor(Color(hex: "94A3B8"))
                        }
                    }
                }
            }

            Spacer()

            if isHovered {
                if container.isRunning {
                    Button(action: {
                        viewModel.confirmStopContainer(container)
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "stop.fill")
                                .font(.system(size: 8))
                            Text("Stop")
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundColor(Color(hex: "EF4444"))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color(hex: "FEE2E2"))
                        .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                } else {
                    Button(action: {
                        Task {
                            await viewModel.startContainer(container)
                        }
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 8))
                            Text("Start")
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundColor(Color(hex: "10B981"))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color(hex: "DCFCE7"))
                        .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color(hex: isHovered ? "CBD5E1" : "E2E8F0"), lineWidth: 1)
        )
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
    }
}

struct StatusBadge: View {
    let status: String

    private var displayStatus: String {
        if status.lowercased().contains("up") {
            return "Running"
        } else if status.lowercased().contains("exited") {
            return "Exited"
        } else if status.lowercased().contains("created") {
            return "Created"
        } else {
            return status.components(separatedBy: " ").first ?? status
        }
    }

    private var colors: (bg: String, text: String) {
        if status.lowercased().contains("up") {
            return ("DCFCE7", "166534")
        } else if status.lowercased().contains("exited") {
            return ("F1F5F9", "475569")
        } else {
            return ("FEF3C7", "92400E")
        }
    }

    var body: some View {
        Text(displayStatus)
            .font(.system(size: 10, weight: .semibold))
            .textCase(.uppercase)
            .tracking(0.3)
            .foregroundColor(Color(hex: colors.text))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Color(hex: colors.bg))
            .cornerRadius(4)
    }
}
