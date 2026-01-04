import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: MonitorViewModel
    @State private var selectedTab = 0

    var body: some View {
        VStack(spacing: 0) {
            HeaderView()

            TabSelector(selectedTab: $selectedTab)
                .padding(.horizontal, 16)
                .padding(.top, 12)

            ScrollView {
                VStack(spacing: 16) {
                    if selectedTab == 0 {
                        PortListView()
                    } else {
                        ContainerListView()
                    }
                }
                .padding(16)
            }

            if let error = viewModel.errorMessage {
                ErrorBanner(message: error) {
                    viewModel.errorMessage = nil
                }
            }
        }
        .background(Color(hex: "F8FAFB"))
        .onAppear {
            Task {
                await viewModel.refresh()
            }
        }
        .confirmationDialog(
            "Kill Process",
            isPresented: $viewModel.showingKillConfirmation,
            titleVisibility: .visible
        ) {
            Button("Kill \(viewModel.processToKill?.displayName ?? "")", role: .destructive) {
                Task {
                    await viewModel.killConfirmedProcess()
                }
            }
            Button("Cancel", role: .cancel) {
                viewModel.cancelKill()
            }
        } message: {
            Text("This will terminate the process and free up port \(viewModel.processToKill?.portSummary ?? ""). This action cannot be undone.")
        }
        .confirmationDialog(
            "Stop Container",
            isPresented: $viewModel.showingStopConfirmation,
            titleVisibility: .visible
        ) {
            Button("Stop \(viewModel.containerToStop?.displayName ?? "")", role: .destructive) {
                Task {
                    await viewModel.stopConfirmedContainer()
                }
            }
            Button("Cancel", role: .cancel) {
                viewModel.cancelStop()
            }
        } message: {
            Text("This will stop the Docker container. You can restart it later.")
        }
    }
}

struct HeaderView: View {
    @EnvironmentObject var viewModel: MonitorViewModel

    var body: some View {
        HStack {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(hex: "0D9488"))
                    .frame(width: 32, height: 32)
                    .overlay(
                        Text("LS")
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white)
                    )

                Text("Local Stack Monitor")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color(hex: "0F172A"))
            }

            Spacer()

            Button(action: {
                Task {
                    await viewModel.refresh()
                }
            }) {
                Image(systemName: viewModel.isLoading ? "arrow.triangle.2.circlepath" : "arrow.clockwise")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color(hex: "475569"))
                    .rotationEffect(.degrees(viewModel.isLoading ? 360 : 0))
                    .animation(viewModel.isLoading ? .linear(duration: 1).repeatForever(autoreverses: false) : .default, value: viewModel.isLoading)
            }
            .buttonStyle(.plain)
            .frame(width: 28, height: 28)
            .background(Color(hex: "F1F5F9"))
            .cornerRadius(6)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(hex: "E2E8F0")),
            alignment: .bottom
        )
    }
}

struct TabSelector: View {
    @Binding var selectedTab: Int
    @EnvironmentObject var viewModel: MonitorViewModel

    var body: some View {
        HStack(spacing: 4) {
            TabButton(
                title: "Ports",
                count: viewModel.groupedProcesses.count,
                isSelected: selectedTab == 0
            ) {
                selectedTab = 0
            }

            TabButton(
                title: "Docker",
                count: viewModel.dockerContainers.filter { $0.isRunning }.count,
                isSelected: selectedTab == 1,
                isAvailable: viewModel.isDockerAvailable
            ) {
                selectedTab = 1
            }
        }
        .padding(4)
        .background(Color(hex: "F1F5F9"))
        .cornerRadius(8)
    }
}

struct TabButton: View {
    let title: String
    let count: Int
    let isSelected: Bool
    var isAvailable: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))

                if count > 0 {
                    Text("\(count)")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(isSelected ? Color(hex: "0D9488").opacity(0.15) : Color(hex: "E2E8F0"))
                        .foregroundColor(isSelected ? Color(hex: "0D9488") : Color(hex: "475569"))
                        .cornerRadius(4)
                }

                if !isAvailable {
                    Image(systemName: "exclamationmark.circle")
                        .font(.system(size: 10))
                        .foregroundColor(Color(hex: "94A3B8"))
                }
            }
            .foregroundColor(isSelected ? Color(hex: "0F172A") : Color(hex: "475569"))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? Color.white : Color.clear)
            .cornerRadius(6)
            .shadow(color: isSelected ? Color.black.opacity(0.05) : Color.clear, radius: 2, y: 1)
        }
        .buttonStyle(.plain)
        .opacity(isAvailable ? 1 : 0.6)
    }
}

struct ErrorBanner: View {
    let message: String
    let onDismiss: () -> Void

    var body: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(Color(hex: "EF4444"))

            Text(message)
                .font(.system(size: 12))
                .foregroundColor(Color(hex: "991B1B"))

            Spacer()

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(Color(hex: "991B1B"))
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(Color(hex: "FEE2E2"))
        .cornerRadius(8)
        .padding(16)
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
