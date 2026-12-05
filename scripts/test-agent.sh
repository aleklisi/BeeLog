#!/bin/bash
# scripts/test-agent.sh <agent-name> [test-type]
# Runs tests for a specific agent in their isolated environment

set -e

AGENT="${1:-}"
TEST_TYPE="${2:-all}"

if [ -z "$AGENT" ]; then
    echo "Usage: $0 <agent-name> [test-type]"
    echo "Valid agents: codex, agy, kilo, claude"
    echo "Test types: all, elm, e2e, rules, openspec"
    exit 1
fi

VALID_AGENTS=("codex" "agy" "kilo" "claude" "opencode")
if [[ ! " ${VALID_AGENTS[@]} " =~ " ${AGENT} " ]]; then
    echo "Invalid agent: $AGENT"
    exit 1
fi

MAIN_REPO=$(pwd)
WORKTREE_DIR="$MAIN_REPO/../BeeLog-agent-$AGENT"

declare -A VITE_PORTS=(["codex"]=5174 ["agy"]=5175 ["kilo"]=5176 ["claude"]=5177 ["opencode"]=5178)
declare -A FS_PORTS=(["codex"]=8081 ["agy"]=8082 ["kilo"]=8083 ["claude"]=8084 ["opencode"]=8085)

VITE_PORT=${VITE_PORTS[$AGENT]}
FS_PORT=${FS_PORTS[$AGENT]}

if [ ! -d "$WORKTREE_DIR" ]; then
    echo "Worktree not found: $WORKTREE_DIR"
    exit 1
fi

cd "$WORKTREE_DIR"

echo "Running tests for $AGENT (port: Vite=$VITE_PORT, FS=$FS_PORT)"

case "$TEST_TYPE" in
    elm)
        echo "=== Elm Unit Tests ==="
        make elm_test
        ;;
    e2e)
        echo "=== Playwright E2E Tests ==="
        export PLAYWRIGHT_BASE_URL=http://localhost:$VITE_PORT
        npx playwright test --baseURL=http://localhost:$VITE_PORT
        ;;
    rules)
        echo "=== Firestore Rules Tests ==="
        export FIRESTORE_EMULATOR_HOST=localhost:$FS_PORT
        firebase emulators:exec --project demo-beelog-$AGENT --only auth,firestore \
            "node scripts/firestore-rules-test.mjs"
        ;;
    openspec)
        echo "=== OpenSpec Validation ==="
        make test_openspec
        ;;
    all|"")
        echo "=== Full Test Suite ==="
        make test_all
        ;;
    *)
        echo "Unknown test type: $TEST_TYPE"
        echo "Valid: all, elm, e2e, rules, openspec"
        exit 1
        ;;
esac