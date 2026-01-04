import SwiftUI

struct PortListView: View {
    @EnvironmentObject var viewModel: MonitorViewModel

    var body: some View {
        VStack(spacing: 12) {
            if viewModel.groupedProcesses.isEmpty {
                EmptyStateView(
                    icon: "network.slash",
                    title: "No listening ports",
                    subtitle: "No processes are currently listening on any ports"
                )
            } else {
                ForEach(viewModel.groupedProcesses) { process in
                    ProcessRowView(process: process)
                }
            }
        }
    }
}

struct ProcessRowView: View {
    @EnvironmentObject var viewModel: MonitorViewModel
    let process: GroupedProcess
    @State private var isHovered = false

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(Color(hex: "10B981"))
                .frame(width: 8, height: 8)
                .padding(.top, 6)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(process.displayName)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color(hex: "0F172A"))

                    Text("PID \(process.pid)")
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundColor(Color(hex: "94A3B8"))
                }

                HStack(spacing: 6) {
                    ForEach(process.ports, id: \.id) { port in
                        PortBadge(port: port.port, address: port.displayAddress)
                    }
                }
            }

            Spacer()

            if isHovered {
                Button(action: {
                    viewModel.confirmKillProcess(process)
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "xmark")
                            .font(.system(size: 10, weight: .semibold))
                        Text("Kill")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundColor(Color(hex: "EF4444"))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color(hex: "FEE2E2"))
                    .cornerRadius(6)
                }
                .buttonStyle(.plain)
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

struct PortBadge: View {
    let port: Int
    let address: String

    var body: some View {
        HStack(spacing: 4) {
            Text(":\(port)")
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundColor(Color(hex: "0D9488"))

            if address != "all interfaces" {
                Text(address)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(Color(hex: "94A3B8"))
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(hex: "CCFBF1"))
        .cornerRadius(4)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(Color(hex: "94A3B8"))

            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color(hex: "475569"))

            Text(subtitle)
                .font(.system(size: 12))
                .foregroundColor(Color(hex: "94A3B8"))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .padding(.horizontal, 20)
        .background(Color.white)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color(hex: "E2E8F0"), lineWidth: 1)
        )
    }
}
