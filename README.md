# Local Stack Monitor

A lightweight macOS menu bar app that shows all processes listening on localhost ports and Docker containers. Quickly identify and kill stray dev servers, APIs, and containers.

![macOS 13+](https://img.shields.io/badge/macOS-13%2B-blue)
![Swift 5](https://img.shields.io/badge/Swift-5-orange)
![License MIT](https://img.shields.io/badge/License-MIT-green)

## Features

- **Port Monitoring** - See all processes listening on TCP ports
- **Docker Integration** - List and manage Docker containers
- **One-Click Kill** - Stop processes and containers with confirmation
- **Minimal Footprint** - Lives in your menu bar, out of the way
- **No Dependencies** - Pure Swift, no external libraries

## Installation

### Download DMG (Recommended)

1. Go to [Releases](../../releases)
2. Download the latest `.dmg` file
3. Open the DMG and drag "Local Stack Monitor" to Applications
4. Launch from Applications or Spotlight

### Build from Source

Requirements:
- macOS 13.0+
- Xcode 15.0+

```bash
git clone https://github.com/Shaun-Regenbaum/Local-Stack-Monitor.git
cd Local-Stack-Monitor/LocalStackMonitor
open LocalStackMonitor.xcodeproj
```

Then build and run in Xcode (Cmd+R).

## Usage

1. Click the network icon in your menu bar
2. View running ports and Docker containers in the popup
3. Hover over any item to reveal the Kill/Stop button
4. Confirm the action when prompted

### Tabs

- **Ports** - All processes listening on TCP ports (via `lsof`)
- **Docker** - All Docker containers (requires Docker to be running)

## How It Works

- **Port Detection**: Runs `lsof -iTCP -sTCP:LISTEN -P -n` to find listening processes
- **Docker**: Uses `docker ps` CLI commands to list containers
- **Kill Process**: Sends `SIGTERM` followed by `SIGKILL` if needed
- **Stop Container**: Runs `docker stop` with a 5-second timeout

## Privacy & Security

- **No network requests** - Everything runs locally
- **No analytics** - We don't track anything
- **No sandbox** - Required to access process info and Docker

## Requirements

- macOS 13.0 (Ventura) or later
- Docker Desktop (optional, for Docker tab)

## Contributing

Pull requests welcome! Please open an issue first to discuss major changes.

## License

MIT License - see [LICENSE](LICENSE) for details.
