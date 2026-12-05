#!/bin/bash
# scripts/create-pr.sh <agent-name> <task-id> [title]
# Creates a PR for the agent's completed task

set -e

AGENT="${1:-}"
TASK_ID="${2:-}"
TITLE="${3:-}"

if [ -z "$AGENT" ] || [ -z "$TASK_ID" ]; then
    echo "Usage: $0 <agent-name> <task-id> [title]"
    echo "Example: $0 codex T1 \"Add apiary map from address\""
    exit 1
fi

VALID_AGENTS=("codex" "agy" "kilo" "claude" "opencode")
if [[ ! " ${VALID_AGENTS[@]} " =~ " ${AGENT} " ]]; then
    echo "Invalid agent: $AGENT"
    exit 1
fi

MAIN_REPO=$(pwd)
WORKTREE_DIR="$MAIN_REPO/../BeeLog-agent-$AGENT"

if [ ! -d "$WORKTREE_DIR" ]; then
    echo "Worktree not found: $WORKTREE_DIR"
    exit 1
fi

cd "$WORKTREE_DIR"

# Determine branch name
BRANCH=$(git branch --show-current)
if [[ ! "$BRANCH" =~ ^feature/$AGENT- ]]; then
    echo "Warning: Not on expected feature branch. Current: $BRANCH"
    read -p "Continue anyway? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Run tests first
echo "Running tests before PR creation..."
make test_all || {
    echo "Tests failed! Fix before creating PR."
    exit 1
}

# Check for uncommitted changes
if ! git diff-index --quiet HEAD --; then
    echo "Uncommitted changes detected. Committing..."
    git add -A
    git commit -m "feat($TASK_ID): ${TITLE:-$TASK_ID implementation}"
fi

# Push branch
echo "Pushing branch: $BRANCH"
git push origin "$BRANCH"

# Create PR
PR_TITLE="${TITLE:-$TASK_ID: Implementation}"
PR_BODY="Implements task $TASK_ID from openspec change.

Closes task $TASK_ID."

echo "Creating PR..."
gh pr create --title "$PR_TITLE" --body "$PR_BODY"

# Get PR URL
PR_URL=$(gh pr view --json url -q .url)
echo "PR created: $PR_URL"

# Update .agent-assignments.yaml if it exists
ASSIGNMENT_FILE=$(find . -name ".agent-assignments.yaml" 2>/dev/null | head -1)
if [ -n "$ASSIGNMENT_FILE" ]; then
    echo "Updating $ASSIGNMENT_FILE..."
    # This requires yq or manual edit - prompting for now
    echo "MANUAL STEP: Edit $ASSIGNMENT_FILE to set:"
    echo "  status: review"
    echo "  pr: $PR_URL"
    echo "Then commit and push that change."
else
    echo "No .agent-assignments.yaml found in worktree."
fi

echo ""
echo "Done! Next steps:"
echo "1. Update .agent-assignments.yaml with PR URL and status=review"
echo "2. Share PR URL for review"
echo "3. Start next task or wait for review"