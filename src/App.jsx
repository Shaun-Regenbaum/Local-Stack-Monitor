import { useState, useEffect, useCallback } from "react";
import { invoke } from "@tauri-apps/api/core";

// ============ STYLES ============
const styles = `
.app {
  height: 100vh;
  display: flex;
  flex-direction: column;
  background: var(--bg-primary);
}

.header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 16px;
  background: var(--bg-secondary);
  border-bottom: 1px solid var(--border);
  -webkit-app-region: drag;
}

.header-actions {
  -webkit-app-region: no-drag;
}

.logo {
  display: flex;
  align-items: center;
  gap: 10px;
}

.logo-mark {
  width: 28px;
  height: 28px;
  background: var(--accent);
  color: white;
  border-radius: 6px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 11px;
  font-weight: 600;
  font-family: 'IBM Plex Mono', monospace;
}

.logo-text {
  font-size: 14px;
  font-weight: 600;
  color: var(--text-primary);
}

.btn {
  padding: 6px 12px;
  border-radius: 6px;
  font-size: 12px;
  font-weight: 500;
  font-family: inherit;
  border: 1px solid var(--border);
  background: var(--bg-secondary);
  color: var(--text-primary);
  cursor: pointer;
  transition: all 0.15s ease;
  display: inline-flex;
  align-items: center;
  gap: 6px;
}

.btn:hover {
  background: var(--bg-tertiary);
  border-color: var(--border-hover);
}

.btn-icon {
  padding: 6px 8px;
}

.btn-danger {
  color: var(--danger);
  border-color: transparent;
  background: #FEE2E2;
}

.btn-danger:hover {
  background: #FECACA;
}

.btn-success {
  color: var(--success);
  border-color: transparent;
  background: #DCFCE7;
}

.btn-success:hover {
  background: #BBF7D0;
}

.tabs {
  display: flex;
  gap: 4px;
  padding: 12px 16px;
  background: var(--bg-primary);
}

.tabs-inner {
  display: flex;
  gap: 4px;
  padding: 4px;
  background: var(--bg-tertiary);
  border-radius: 8px;
}

.tab {
  padding: 8px 14px;
  border: none;
  background: transparent;
  border-radius: 6px;
  font-size: 13px;
  font-weight: 500;
  color: var(--text-secondary);
  cursor: pointer;
  transition: all 0.15s ease;
  display: flex;
  align-items: center;
  gap: 6px;
}

.tab:hover {
  color: var(--text-primary);
}

.tab.active {
  background: var(--bg-secondary);
  color: var(--text-primary);
  box-shadow: 0 1px 3px rgba(0,0,0,0.1);
}

.tab-count {
  font-size: 11px;
  font-weight: 600;
  font-family: 'IBM Plex Mono', monospace;
  padding: 2px 6px;
  border-radius: 4px;
  background: var(--bg-tertiary);
  color: var(--text-secondary);
}

.tab.active .tab-count {
  background: var(--accent-light);
  color: var(--accent);
}

.content {
  flex: 1;
  overflow-y: auto;
  padding: 0 16px 16px;
}

.process-list {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.process-row {
  display: flex;
  align-items: flex-start;
  gap: 12px;
  padding: 12px;
  background: var(--bg-secondary);
  border: 1px solid var(--border);
  border-radius: 8px;
  transition: all 0.15s ease;
}

.process-row:hover {
  border-color: var(--border-hover);
}

.process-row:hover .row-actions {
  opacity: 1;
}

.status-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  margin-top: 5px;
  flex-shrink: 0;
}

.status-dot.running {
  background: var(--success);
}

.status-dot.stopped {
  background: var(--text-muted);
}

.process-info {
  flex: 1;
  min-width: 0;
}

.process-header {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 4px;
}

.process-name {
  font-size: 13px;
  font-weight: 500;
  color: var(--text-primary);
}

.process-pid {
  font-size: 10px;
  font-weight: 500;
  font-family: 'IBM Plex Mono', monospace;
  color: var(--text-muted);
}

.process-image {
  font-size: 11px;
  font-family: 'IBM Plex Mono', monospace;
  color: var(--text-secondary);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  margin-bottom: 6px;
}

.port-badges {
  display: flex;
  flex-wrap: wrap;
  gap: 4px;
}

.port-badge {
  font-size: 11px;
  font-weight: 600;
  font-family: 'IBM Plex Mono', monospace;
  padding: 3px 8px;
  border-radius: 4px;
  background: var(--accent-light);
  color: var(--accent);
}

.status-badge {
  font-size: 10px;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.03em;
  padding: 3px 8px;
  border-radius: 4px;
}

.status-badge.running {
  background: #DCFCE7;
  color: #166534;
}

.status-badge.exited {
  background: var(--bg-tertiary);
  color: var(--text-secondary);
}

.row-actions {
  opacity: 0;
  transition: opacity 0.15s ease;
  flex-shrink: 0;
}

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 40px 20px;
  background: var(--bg-secondary);
  border: 1px solid var(--border);
  border-radius: 8px;
  text-align: center;
}

.empty-icon {
  font-size: 32px;
  margin-bottom: 12px;
  opacity: 0.5;
}

.empty-title {
  font-size: 14px;
  font-weight: 600;
  color: var(--text-secondary);
  margin-bottom: 4px;
}

.empty-subtitle {
  font-size: 12px;
  color: var(--text-muted);
}

.modal-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.4);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 100;
}

.modal {
  background: var(--bg-secondary);
  border-radius: 12px;
  padding: 20px;
  width: 320px;
  box-shadow: 0 20px 40px rgba(0, 0, 0, 0.2);
}

.modal-title {
  font-size: 15px;
  font-weight: 600;
  color: var(--text-primary);
  margin-bottom: 8px;
}

.modal-message {
  font-size: 13px;
  color: var(--text-secondary);
  margin-bottom: 20px;
  line-height: 1.5;
}

.modal-actions {
  display: flex;
  gap: 8px;
  justify-content: flex-end;
}

.loading-spinner {
  display: inline-block;
  width: 14px;
  height: 14px;
  border: 2px solid var(--border);
  border-top-color: var(--accent);
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.unavailable-msg {
  font-size: 11px;
  color: var(--text-muted);
  display: flex;
  align-items: center;
  gap: 4px;
}
`;

// ============ COMPONENTS ============

const Header = ({ onRefresh, isLoading }) => (
  <header className="header">
    <div className="logo">
      <div className="logo-mark">LS</div>
      <span className="logo-text">Local Stack Monitor</span>
    </div>
    <div className="header-actions">
      <button className="btn btn-icon" onClick={onRefresh} disabled={isLoading}>
        {isLoading ? <span className="loading-spinner" /> : <RefreshIcon />}
      </button>
    </div>
  </header>
);

const Tabs = ({ activeTab, onTabChange, portCount, containerCount, dockerAvailable }) => (
  <div className="tabs">
    <div className="tabs-inner">
      <button
        className={`tab ${activeTab === "ports" ? "active" : ""}`}
        onClick={() => onTabChange("ports")}
      >
        Ports
        {portCount > 0 && <span className="tab-count">{portCount}</span>}
      </button>
      <button
        className={`tab ${activeTab === "docker" ? "active" : ""}`}
        onClick={() => onTabChange("docker")}
      >
        Docker
        {dockerAvailable && containerCount > 0 && (
          <span className="tab-count">{containerCount}</span>
        )}
        {!dockerAvailable && (
          <span className="unavailable-msg">off</span>
        )}
      </button>
    </div>
  </div>
);

const ProcessRow = ({ process, onKill }) => (
  <div className="process-row">
    <div className="status-dot running" />
    <div className="process-info">
      <div className="process-header">
        <span className="process-name">{process.name || "Unknown"}</span>
        <span className="process-pid">PID {process.pid}</span>
      </div>
      <div className="port-badges">
        {process.ports.map((port, i) => (
          <span key={i} className="port-badge">:{port}</span>
        ))}
      </div>
    </div>
    <div className="row-actions">
      <button className="btn btn-danger" onClick={() => onKill(process)}>
        <XIcon /> Kill
      </button>
    </div>
  </div>
);

const ContainerRow = ({ container, onStop, onStart }) => {
  const isRunning = container.status.toLowerCase().includes("up");

  return (
    <div className="process-row">
      <div className={`status-dot ${isRunning ? "running" : "stopped"}`} />
      <div className="process-info">
        <div className="process-header">
          <span className="process-name">{container.names || container.id.slice(0, 12)}</span>
          <span className="process-pid">{container.id.slice(0, 12)}</span>
        </div>
        <div className="process-image">{container.image}</div>
        <div className="port-badges">
          <span className={`status-badge ${isRunning ? "running" : "exited"}`}>
            {isRunning ? "Running" : "Stopped"}
          </span>
          {container.ports && container.ports.split(",").slice(0, 2).map((port, i) => (
            <span key={i} className="port-badge">{port.trim()}</span>
          ))}
        </div>
      </div>
      <div className="row-actions">
        {isRunning ? (
          <button className="btn btn-danger" onClick={() => onStop(container)}>
            <StopIcon /> Stop
          </button>
        ) : (
          <button className="btn btn-success" onClick={() => onStart(container)}>
            <PlayIcon /> Start
          </button>
        )}
      </div>
    </div>
  );
};

const EmptyState = ({ icon, title, subtitle }) => (
  <div className="empty-state">
    <div className="empty-icon">{icon}</div>
    <div className="empty-title">{title}</div>
    <div className="empty-subtitle">{subtitle}</div>
  </div>
);

const ConfirmModal = ({ title, message, onConfirm, onCancel, confirmText = "Confirm", danger = true }) => (
  <div className="modal-overlay" onClick={onCancel}>
    <div className="modal" onClick={e => e.stopPropagation()}>
      <div className="modal-title">{title}</div>
      <div className="modal-message">{message}</div>
      <div className="modal-actions">
        <button className="btn" onClick={onCancel}>Cancel</button>
        <button className={`btn ${danger ? "btn-danger" : "btn-success"}`} onClick={onConfirm}>
          {confirmText}
        </button>
      </div>
    </div>
  </div>
);

// Icons
const RefreshIcon = () => (
  <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
    <path d="M21 2v6h-6M3 12a9 9 0 0 1 15-6.7L21 8M3 22v-6h6M21 12a9 9 0 0 1-15 6.7L3 16" />
  </svg>
);

const XIcon = () => (
  <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
    <path d="M18 6L6 18M6 6l12 12" />
  </svg>
);

const StopIcon = () => (
  <svg width="10" height="10" viewBox="0 0 24 24" fill="currentColor">
    <rect x="4" y="4" width="16" height="16" rx="2" />
  </svg>
);

const PlayIcon = () => (
  <svg width="10" height="10" viewBox="0 0 24 24" fill="currentColor">
    <polygon points="5,3 19,12 5,21" />
  </svg>
);

// ============ MAIN APP ============

function App() {
  const [activeTab, setActiveTab] = useState("ports");
  const [processes, setProcesses] = useState([]);
  const [containers, setContainers] = useState([]);
  const [dockerAvailable, setDockerAvailable] = useState(false);
  const [isLoading, setIsLoading] = useState(false);
  const [confirmAction, setConfirmAction] = useState(null);

  const refresh = useCallback(async () => {
    setIsLoading(true);
    try {
      const [portsResult, dockerResult] = await Promise.all([
        invoke("scan_ports"),
        invoke("list_containers").catch(() => ({ available: false, containers: [] }))
      ]);

      setProcesses(portsResult);
      setDockerAvailable(dockerResult.available);
      setContainers(dockerResult.containers || []);
    } catch (error) {
      console.error("Failed to refresh:", error);
    }
    setIsLoading(false);
  }, []);

  useEffect(() => {
    refresh();
  }, [refresh]);

  const handleKillProcess = async (process) => {
    setConfirmAction({
      type: "kill",
      target: process,
      title: `Kill ${process.name}?`,
      message: `This will terminate the process (PID ${process.pid}) listening on port ${process.ports.join(", ")}. This action cannot be undone.`,
      onConfirm: async () => {
        try {
          await invoke("kill_process", { pid: process.pid });
          await refresh();
        } catch (error) {
          console.error("Failed to kill process:", error);
        }
        setConfirmAction(null);
      }
    });
  };

  const handleStopContainer = async (container) => {
    setConfirmAction({
      type: "stop",
      target: container,
      title: `Stop ${container.names || container.id.slice(0, 12)}?`,
      message: `This will stop the Docker container. You can restart it later.`,
      onConfirm: async () => {
        try {
          await invoke("stop_container", { id: container.id });
          await refresh();
        } catch (error) {
          console.error("Failed to stop container:", error);
        }
        setConfirmAction(null);
      }
    });
  };

  const handleStartContainer = async (container) => {
    try {
      await invoke("start_container", { id: container.id });
      await refresh();
    } catch (error) {
      console.error("Failed to start container:", error);
    }
  };

  const runningContainerCount = containers.filter(c =>
    c.status.toLowerCase().includes("up")
  ).length;

  return (
    <>
      <style>{styles}</style>
      <div className="app">
        <Header onRefresh={refresh} isLoading={isLoading} />
        <Tabs
          activeTab={activeTab}
          onTabChange={setActiveTab}
          portCount={processes.length}
          containerCount={runningContainerCount}
          dockerAvailable={dockerAvailable}
        />
        <div className="content">
          {activeTab === "ports" && (
            <div className="process-list">
              {processes.length === 0 ? (
                <EmptyState
                  icon="🔌"
                  title="No listening ports"
                  subtitle="No processes are currently listening on any ports"
                />
              ) : (
                processes.map((process, i) => (
                  <ProcessRow key={i} process={process} onKill={handleKillProcess} />
                ))
              )}
            </div>
          )}
          {activeTab === "docker" && (
            <div className="process-list">
              {!dockerAvailable ? (
                <EmptyState
                  icon="🐳"
                  title="Docker not available"
                  subtitle="Docker is not installed or not running"
                />
              ) : containers.length === 0 ? (
                <EmptyState
                  icon="📦"
                  title="No containers"
                  subtitle="No Docker containers found"
                />
              ) : (
                containers.map((container, i) => (
                  <ContainerRow
                    key={i}
                    container={container}
                    onStop={handleStopContainer}
                    onStart={handleStartContainer}
                  />
                ))
              )}
            </div>
          )}
        </div>
        {confirmAction && (
          <ConfirmModal
            title={confirmAction.title}
            message={confirmAction.message}
            confirmText={confirmAction.type === "kill" ? "Kill" : "Stop"}
            onConfirm={confirmAction.onConfirm}
            onCancel={() => setConfirmAction(null)}
          />
        )}
      </div>
    </>
  );
}

export default App;
