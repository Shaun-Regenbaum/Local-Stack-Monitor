# Local Stack Monitor

A lightweight macOS menu bar app that shows all processes listening on localhost ports and Docker containers. Quickly identify and kill stray dev servers, APIs, and containers.

![macOS 10.15+](https://img.shields.io/badge/macOS-10.15%2B-blue)
![Tauri v2](https://img.shields.io/badge/Tauri-v2-orange)
![License MIT](https://img.shields.io/badge/License-MIT-green)

## Features

- **Port Monitoring** - See all processes listening on TCP ports
- **Docker Integration** - List and manage Docker containers
- **One-Click Kill** - Stop processes and containers with confirmation
- **System Tray** - Lives in your menu bar, click to open
- **Lightweight** - ~8MB app size, minimal resource usage

## Installation

### Download DMG (Recommended)

1. Go to [Releases](../../releases)
2. Download the latest `.dmg` file
3. Open the DMG and drag "Local Stack Monitor" to Applications
4. Launch from Applications or Spotlight

### Build from Source

Requirements:
- macOS 10.15+
- [Rust](https://rustup.rs/)
- [Bun](https://bun.sh/) (or Node.js)

```bash
# Clone the repo
git clone https://github.com/Shaun-Regenbaum/Local-Stack-Monitor.git
cd Local-Stack-Monitor

# Install dependencies
bun install

# Run in development mode
bun tauri dev

# Build for production
bun tauri build
```

The built `.dmg` will be in `src-tauri/target/release/bundle/dmg/`.

## Usage

1. Click the teal circle icon in your menu bar
2. View running ports and Docker containers in the popup
3. Hover over any item to reveal the Kill/Stop button
4. Confirm the action when prompted
5. Right-click the tray icon for menu (Quit)

### Tabs

- **Ports** - All processes listening on TCP ports (via `lsof`)
- **Docker** - All Docker containers (requires Docker to be running)

## How It Works

- **Port Detection**: Runs `lsof -iTCP -sTCP:LISTEN -P -n` to find listening processes
- **Docker**: Uses `docker ps` CLI commands to list containers
- **Kill Process**: Sends `SIGTERM` followed by `SIGKILL` if needed
- **Stop Container**: Runs `docker stop` with a 5-second timeout

## Tech Stack

- **[Tauri v2](https://v2.tauri.app/)** - Native app framework
- **Rust** - Backend commands and system integration
- **React** - Frontend UI
- **Vite** - Build tooling
- **Bun** - Package manager

## Privacy & Security

- **No network requests** - Everything runs locally
- **No analytics** - We don't track anything
- **Open source** - Inspect the code yourself

## Requirements

- macOS 10.15 (Catalina) or later
- Docker Desktop (optional, for Docker tab)

## Contributing

Pull requests welcome! Please open an issue first to discuss major changes.

## License

MIT License - see [LICENSE](LICENSE) for details.
