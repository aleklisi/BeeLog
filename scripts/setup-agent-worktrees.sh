#!/bin/bash
# scripts/setup-agent-worktrees.sh
# Run ONCE from main repo to create all agent worktrees

set -e

MAIN_REPO=$(pwd)
AGENTS=("codex" "agy" "kilo" "claude" "opencode")

echo "Setting up agent worktrees from $MAIN_REPO"

for agent in "${AGENTS[@]}"; do
    WORKTREE_DIR="$MAIN_REPO/../BeeLog-agent-$agent"
    BRANCH="feature/$agent-init"
    
    if [ -d "$WORKTREE_DIR" ]; then
        echo "Worktree for $agent already exists at $WORKTREE_DIR"
        continue
    fi
    
    echo "Creating worktree for $agent at $WORKTREE_DIR"
    git worktree add "$WORKTREE_DIR" -b "$BRANCH"
    
    # Symlink node_modules and package-lock.json
    cd "$WORKTREE_DIR"
    ln -s ../../BeeLog/node_modules node_modules 2>/dev/null || true
    ln -s ../../BeeLog/package-lock.json package-lock.json 2>/dev/null || true
    
    # Create emulator data dir
    mkdir -p emulator-data
    
    # Copy firebase.json and update project ID
    cp ../../BeeLog/firebase.json .
    sed -i '' "s/\"projectId\": \"demo-beelog\"/\"projectId\": \"demo-beelog-$agent\"/" firebase.json
    
    echo "  -> Created worktree, symlinked deps, configured firebase.json"
done

echo ""
echo "All worktrees created. Next steps:"
echo "  1. Run './scripts/start-agent.sh <agent-name>' to launch environment"
echo "  2. Each agent reads AGENTS_WORKFLOW.md for instructions"
echo ""
echo "Worktree locations:"
for agent in "${AGENTS[@]}"; do
    echo "  $agent: $MAIN_REPO/../BeeLog-agent-$agent"
done