use serde::{Deserialize, Serialize};
use std::collections::HashMap;
use std::process::Command;
use tauri::{
    menu::{MenuBuilder, MenuItemBuilder},
    tray::{MouseButton, MouseButtonState, TrayIconBuilder, TrayIconEvent},
    Manager,
};

// ============ DATA STRUCTURES ============

#[derive(Debug, Serialize, Clone)]
pub struct PortProcess {
    pub name: String,
    pub pid: i32,
    pub ports: Vec<u16>,
}

#[derive(Debug, Serialize, Deserialize, Clone)]
pub struct DockerContainer {
    #[serde(rename = "ID")]
    pub id: String,
    #[serde(rename = "Image")]
    pub image: String,
    #[serde(rename = "Command")]
    pub command: String,
    #[serde(rename = "Status")]
    pub status: String,
    #[serde(rename = "Ports")]
    pub ports: String,
    #[serde(rename = "Names")]
    pub names: String,
}

#[derive(Debug, Serialize)]
pub struct DockerResult {
    pub available: bool,
    pub containers: Vec<DockerContainer>,
}

// ============ PORT SCANNING ============

fn do_scan_ports() -> Vec<PortProcess> {
    let output = Command::new("lsof")
        .args(["-iTCP", "-sTCP:LISTEN", "-P", "-n"])
        .output();

    let output = match output {
        Ok(o) => o,
        Err(_) => return vec![],
    };

    let stdout = String::from_utf8_lossy(&output.stdout);
    parse_lsof_output(&stdout)
}

#[tauri::command]
fn scan_ports() -> Vec<PortProcess> {
    do_scan_ports()
}

fn parse_lsof_output(output: &str) -> Vec<PortProcess> {
    let mut process_map: HashMap<i32, (String, Vec<u16>)> = HashMap::new();

    for line in output.lines().skip(1) {
        let parts: Vec<&str> = line.split_whitespace().collect();
        if parts.len() < 9 {
            continue;
        }

        let name = parts[0].to_string();
        let pid: i32 = match parts[1].parse() {
            Ok(p) => p,
            Err(_) => continue,
        };

        let name_col = parts[8];
        if let Some(port) = extract_port(name_col) {
            process_map
                .entry(pid)
                .or_insert_with(|| (name, vec![]))
                .1
                .push(port);
        }
    }

    let mut processes: Vec<PortProcess> = process_map
        .into_iter()
        .map(|(pid, (name, mut ports))| {
            ports.sort();
            ports.dedup();
            PortProcess { name, pid, ports }
        })
        .collect();

    processes.sort_by(|a, b| a.name.to_lowercase().cmp(&b.name.to_lowercase()));
    processes
}

fn extract_port(name: &str) -> Option<u16> {
    let parts: Vec<&str> = name.rsplitn(2, ':').collect();
    if !parts.is_empty() {
        parts[0].parse().ok()
    } else {
        None
    }
}

// ============ DOCKER ============

fn do_list_containers() -> DockerResult {
    let check = Command::new("docker")
        .args(["version", "--format", "{{.Server.Version}}"])
        .output();

    let available = match check {
        Ok(o) => o.status.success() && !o.stdout.is_empty(),
        Err(_) => false,
    };

    if !available {
        return DockerResult {
            available: false,
            containers: vec![],
        };
    }

    let output = Command::new("docker")
        .args(["ps", "-a", "--format", "{{json .}}"])
        .output();

    let output = match output {
        Ok(o) => o,
        Err(_) => {
            return DockerResult {
                available: true,
                containers: vec![],
            }
        }
    };

    let stdout = String::from_utf8_lossy(&output.stdout);
    let containers: Vec<DockerContainer> = stdout
        .lines()
        .filter(|line| !line.is_empty())
        .filter_map(|line| serde_json::from_str(line).ok())
        .collect();

    DockerResult {
        available: true,
        containers,
    }
}

#[tauri::command]
fn list_containers() -> DockerResult {
    do_list_containers()
}

fn do_stop_container(id: &str) -> Result<(), String> {
    let output = Command::new("docker")
        .args(["stop", "-t", "5", id])
        .output()
        .map_err(|e| e.to_string())?;

    if output.status.success() {
        Ok(())
    } else {
        Err(String::from_utf8_lossy(&output.stderr).to_string())
    }
}

#[tauri::command]
fn stop_container(id: String) -> Result<(), String> {
    do_stop_container(&id)
}

fn do_start_container(id: &str) -> Result<(), String> {
    let output = Command::new("docker")
        .args(["start", id])
        .output()
        .map_err(|e| e.to_string())?;

    if output.status.success() {
        Ok(())
    } else {
        Err(String::from_utf8_lossy(&output.stderr).to_string())
    }
}

#[tauri::command]
fn start_container(id: String) -> Result<(), String> {
    do_start_container(&id)
}

// ============ PROCESS MANAGEMENT ============

fn do_kill_process(pid: i32) -> Result<(), String> {
    // Try SIGTERM first
    let output = Command::new("kill")
        .args(["-15", &pid.to_string()])
        .output()
        .map_err(|e| e.to_string())?;

    if output.status.success() {
        // Wait a moment, then check if still running
        std::thread::sleep(std::time::Duration::from_millis(500));

        let check = Command::new("kill")
            .args(["-0", &pid.to_string()])
            .output();

        if let Ok(c) = check {
            if c.status.success() {
                // Still running, use SIGKILL
                let _ = Command::new("kill")
                    .args(["-9", &pid.to_string()])
                    .output();
            }
        }
        Ok(())
    } else {
        // Try SIGKILL as fallback
        let kill_output = Command::new("kill")
            .args(["-9", &pid.to_string()])
            .output()
            .map_err(|e| e.to_string())?;

        if kill_output.status.success() {
            Ok(())
        } else {
            Err(String::from_utf8_lossy(&kill_output.stderr).to_string())
        }
    }
}

#[tauri::command]
fn kill_process(pid: i32) -> Result<(), String> {
    do_kill_process(pid)
}

// ============ TRAY SETUP ============

fn setup_tray(app: &tauri::App) -> Result<(), Box<dyn std::error::Error>> {
    let quit = MenuItemBuilder::with_id("quit", "Quit").build(app)?;
    let menu = MenuBuilder::new(app).item(&quit).build()?;

    let _tray = TrayIconBuilder::new()
        .icon(app.default_window_icon().unwrap().clone())
        .icon_as_template(true)
        .menu(&menu)
        .show_menu_on_left_click(false)
        .on_tray_icon_event(|tray, event| {
            if let TrayIconEvent::Click {
                button: MouseButton::Left,
                button_state: MouseButtonState::Up,
                ..
            } = event
            {
                let app = tray.app_handle();
                if let Some(window) = app.get_webview_window("main") {
                    if window.is_visible().unwrap_or(false) {
                        let _ = window.hide();
                    } else {
                        let _ = window.show();
                        let _ = window.set_focus();
                    }
                }
            }
        })
        .on_menu_event(|app, event| {
            if event.id().as_ref() == "quit" {
                app.exit(0);
            }
        })
        .build(app)?;

    Ok(())
}

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .plugin(tauri_plugin_shell::init())
        .setup(|app| {
            setup_tray(app)?;

            // Hide window initially, show via tray click
            if let Some(window) = app.get_webview_window("main") {
                let _ = window.hide();
            }

            Ok(())
        })
        .invoke_handler(tauri::generate_handler![
            scan_ports,
            list_containers,
            stop_container,
            start_container,
            kill_process,
        ])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}
