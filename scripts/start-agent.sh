#!/bin/bash
# scripts/start-agent.sh <agent-name>
# Launches tmux session with all services for the agent

set -e

AGENT="${1:-}"
if [ -z "$AGENT" ]; then
    echo "Usage: $0 <agent-name>"
    echo "Valid agents: codex, agy, kilo, claude"
    exit 1
fi

VALID_AGENTS=("codex" "agy" "kilo" "claude" "opencode")
if [[ ! " ${VALID_AGENTS[@]} " =~ " ${AGENT} " ]]; then
    echo "Invalid agent: $AGENT"
    echo "Valid agents: codex, agy, kilo, claude"
    exit 1
fi

MAIN_REPO=$(pwd)
WORKTREE_DIR="$MAIN_REPO/../BeeLog-agent-$AGENT"
SESSION_NAME="beelog-$AGENT"

# Port assignments
declare -A VITE_PORTS=(["codex"]=5174 ["agy"]=5175 ["kilo"]=5176 ["claude"]=5177 ["opencode"]=5178)
declare -A AUTH_PORTS=(["codex"]=9100 ["agy"]=9101 ["kilo"]=9102 ["claude"]=9103 ["opencode"]=9104)
declare -A FS_PORTS=(["codex"]=8081 ["agy"]=8082 ["kilo"]=8083 ["claude"]=8084 ["opencode"]=8085)
declare -A PW_PORTS=(["codex"]=3100 ["agy"]=3101 ["kilo"]=3102 ["claude"]=3103 ["opencode"]=3104)

VITE_PORT=${VITE_PORTS[$AGENT]}
AUTH_PORT=${AUTH_PORTS[$AGENT]}
FS_PORT=${FS_PORTS[$AGENT]}
PW_PORT=${PW_PORTS[$AGENT]}

if [ ! -d "$WORKTREE_DIR" ]; then
    echo "Worktree not found: $WORKTREE_DIR"
    echo "Run ./scripts/setup-agent-worktrees.sh first"
    exit 1
fi

echo "Starting agent: $AGENT"
echo "Worktree: $WORKTREE_DIR"
echo "Ports: Vite=$VITE_PORT, Auth=$AUTH_PORT, Firestore=$FS_PORT, Playwright=$PW_PORT"

# Kill existing session if any
tmux kill-session -t "$SESSION_NAME" 2>/dev/null || true

# Create new tmux session
tmux new-session -d -s "$SESSION_NAME" -c "$WORKTREE_DIR" -n "editor"

# Pane 1: Editor (already created)
tmux send-keys -t "$SESSION_NAME:editor" "cd $WORKTREE_DIR" Enter
tmux send-keys -t "$SESSION_NAME:editor" "echo '=== AGENT: $AGENT ===' && echo 'Worktree: $WORKTREE_DIR' && echo 'Ports: Vite=$VITE_PORT, Auth=$AUTH_PORT, FS=$FS_PORT, PW=$PW_PORT'" Enter

# Pane 2: Vite dev server
tmux split-window -h -t "$SESSION_NAME:editor" -c "$WORKTREE_DIR"
tmux send-keys -t "$SESSION_NAME:editor.1" "export VITE_PORT=$VITE_PORT && npm run dev" Enter

# Pane 3: Firebase emulators
tmux split-window -v -t "$SESSION_NAME:editor.0" -c "$WORKTREE_DIR"
tmux send-keys -t "$SESSION_NAME:editor.2" "firebase emulators:start --project demo-beelog-$AGENT --only auth,firestore --import=./emulator-data --export-on-exit=./emulator-data" Enter

# Pane 4: Test runner / shell
tmux split-window -v -t "$SESSION_NAME:editor.1" -c "$WORKTREE_DIR"
tmux send-keys -t "$SESSION_NAME:editor.3" "export FIRESTORE_EMULATOR_HOST=localhost:$FS_PORT && export PLAYWRIGHT_BASE_URL=http://localhost:$VITE_PORT && echo 'Ready for tests. Run: make test_all'" Enter

# Layout: even 2x2 grid
tmux select-layout -t "$SESSION_NAME:editor" tiled

# Attach to session
tmux attach-session -t "$SESSION_NAME"