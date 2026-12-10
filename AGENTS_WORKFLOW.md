# Multi-Agent Parallel Workflow Guide

**Purpose:** Enable multiple AI agents (Codex, Agy, Kilo, Claude Code, etc.) to work simultaneously on different tasks from the same OpenSpec change, each in their own Git worktree, with isolated test environments on a single laptop.

---

## 1. Repository Layout

```
/Users/aleksanderlisiecki/
├── BeeLog/                      # Main worktree (main branch)
├── BeeLog-agent-codex/          # Worktree for Codex agent
├── BeeLog-agent-agy/            # Worktree for Agy agent
├── BeeLog-agent-kilo/           # Worktree for Kilo agent
├── BeeLog-agent-claude/         # Worktree for Claude Code agent
├── BeeLog-agent-opencode/       # Worktree for OpenCode agent
```

Each worktree:
- Is a **separate directory** with its own checked-out branch
- Has **own Git history** (branch tracking origin/<branch>)
- Shares `node_modules` via symlink (or runs own `npm ci`)
- Runs **isolated dev servers & emulators** on unique ports

---

## 2. Agent Identity & Port Assignment

| Agent | Worktree Dir | Branch Prefix | Vite | Firebase Auth | Firestore | Playwright |
|-------|--------------|---------------|------|---------------|-----------|------------|
| **Codex** | `BeeLog-agent-codex` | `feature/codex-` | 5174 | 9100 | 8081 | 3100 |
| **Agy** | `BeeLog-agent-agy` | `feature/agy-` | 5175 | 9101 | 8082 | 3101 |
| **Kilo** | `BeeLog-agent-kilo` | `feature/kilo-` | 5176 | 9102 | 8083 | 3102 |
| **Claude** | `BeeLog-agent-claude` | `feature/claude-` | 5177 | 9103 | 8084 | 3103 |
| **OpenCode** | `BeeLog-agent-opencode` | `feature/opencode-` | 5178 | 9104 | 8085 | 3104 |

**Your agent name** = directory name suffix (e.g., `codex`, `agy`, `kilo`, `claude`, `opencode`).

---

## 3. Starting Your Work Session

### Option A: Automated (Recommended)
```bash
# From main repo
./scripts/start-agent.sh <your-agent-name>
# Example: ./scripts/start-agent.sh codex
```
This opens a tmux session with 4 panes:
1. **Editor** (your working directory)
2. **Vite dev server** (your port)
3. **Firebase emulators** (your ports)
4. **Test runner** (ready for commands)

### Option B: Manual
```bash
cd ~/BeeLog-agent-<your-name>

# 1. Ensure deps (first time only)
npm ci  # or use symlinked node_modules from main

# 2. Start Firebase emulators (isolated project + ports)
firebase emulators:start \
  --project demo-beelog-<your-name> \
  --only auth,firestore \
  --import=./emulator-data \
  --export-on-exit=./emulator-data

# 3. Start Vite (in separate terminal)
npm run dev  # Uses port from vite.config.js auto-detection

# 4. You're ready to code + test
```

---

## 4. Task Assignment Protocol

**Source of truth:** `openspec/changes/<feature-name>/.agent-assignments.yaml`

```yaml
tasks:
  - id: "T1"
    title: "Add apiary map from address"
    assignee: "codex"
    branch: "feature/codex-T1-apiary-map"
    status: "in_progress"  # pending | in_progress | review | done
    pr: null
  - id: "T2"
    title: "Queen line daily availability"
    assignee: "agy"
    branch: "feature/agy-T2-queen-line"
    status: "pending"
    pr: null
```

### When You Start a Task:
1. **Check `.agent-assignments.yaml`** - find your task (assignee = your agent name)
2. **Create/switch to your branch:**
   ```bash
   git checkout -b feature/<your-name>-T<id>-<short-title>
   # Example: git checkout -b feature/codex-T1-apiary-map
   ```
3. **Update status to `in_progress`** in `.agent-assignments.yaml` and commit:
   ```bash
   git add openspec/changes/<feature>/.agent-assignments.yaml
   git commit -m "chore: claim T1 - apiary map from address"
   ```

### When You Complete a Task:
1. **Run all tests** (see Section 5)
2. **Commit your changes**
3. **Push branch & create PR:**
   ```bash
   git push origin feature/<your-name>-T<id>-<title>
   gh pr create --title "T<id>: <title>" --body "Closes task T<id>"
   ```
4. **Update the spec implementation queue** (`SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`) in the same task if the task added, changed, implemented (wholly/partly), or archived a spec — see the mandatory rule in `AGENTS.md` (§ “OpenSpec — spec implementation queue”). Update the overview table, dependencies, order/phases (renumber if needed), critical path, and “blocks / blocked by” notes; never leave an implemented spec queued as still pending.
5. **Update `.agent-assignments.yaml`:**
   - `status: review`
   - `pr: <pr-url>`
   - Commit & push this update

---

## 5. Running Tests (Isolated per Agent)

### Elm Unit Tests
```bash
# Safe to run in parallel - no shared state
make elm_test
# or: cd frontend && elm-test
```

### Playwright E2E Tests
```bash
# Run against YOUR dev server port
npx playwright test --baseURL=http://localhost:5174
# Or with specific project:
npx playwright test --project=chromium --baseURL=http://localhost:5174
```

### Firestore Rules Tests
```bash
# Point to YOUR Firestore emulator port
FIRESTORE_EMULATOR_HOST=localhost:8081 \
  firebase emulators:exec --project demo-beelog-<your-name> --only auth,firestore \
  "node scripts/firestore-rules-test.mjs"
```

### Full Test Suite (CI-equivalent)
```bash
make test_all
# Runs: elm_test + e2e_test + test_openspec
```

---

## 6. Daily Sync Routine

**Run at start of each session:**
```bash
# 1. Fetch latest main
git fetch origin

# 2. Rebase your branch onto main
git rebase origin/main

# 3. If conflicts - resolve, then:
git rebase --continue

# 4. Pull any updates to shared spec files
git checkout origin/main -- openspec/changes/<feature>/design.md \
  openspec/changes/<feature>/specs/ \
  openspec/changes/<feature>/tasks.md
```

**Never commit directly to `main`.** All changes go through PRs.

---

## 7. File Ownership Rules

| File Type | Who Edits | Conflict Resolution |
|-----------|-----------|---------------------|
| `openspec/changes/<feature>/tasks.md` | **All agents** (append only) | Coordinate via `.agent-assignments.yaml` |
| `openspec/changes/<feature>/design.md` | **All agents** (propose via PR) | Review in PR |
| `openspec/changes/<feature>/specs/**` | **All agents** (propose via PR) | Review in PR |
| `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (spec queue) | **Agent adding/changing/implementing the spec** (same task) | Mandatory update per `AGENTS.md`; keep order/dependencies/critical path consistent |
| `openspec/changes/<feature>/.agent-assignments.yaml` | **Assigned agent only** | Single writer per task |
| Implementation files (`src/**`, `frontend/**`) | **Assigned agent only** | No overlap - tasks partition work |
| `package.json`, `package-lock.json` | **Main repo owner only** | Agents don't touch |
| `vite.config.js`, `playwright.config.js` | **Main repo owner** | Port detection auto-configures |

---

## 8. Port Configuration (Auto-Detection)

**vite.config.js** (already configured):
```js
const worktree = process.cwd().split('/').pop();
const ports = {
  'BeeLog-agent-codex': 5174,
  'BeeLog-agent-agy': 5175,
  'BeeLog-agent-kilo': 5176,
  'BeeLog-agent-claude': 5177,
};
export default defineConfig({
  server: { port: ports[worktree] || 5173 },
});
```

**Firebase emulator ports** set via `firebase.json` per worktree or env vars:
```bash
export FIREBASE_AUTH_EMULATOR_HOST=localhost:9100
export FIRESTORE_EMULATOR_HOST=localhost:8081
```

**Playwright** uses `PLAYWRIGHT_BASE_URL` or `--baseURL` flag.

---

## 9. Creating a Pull Request

```bash
# 1. Ensure all tests pass
make test_all

# 2. Commit any final changes
git add -A
git commit -m "feat(T<id>): <description>"

# 3. Push branch
git push origin feature/<your-name>-T<id>-<title>

# 4. Create PR
gh pr create \
  --title "T<id>: <title>" \
  --body "Implements task T<id> from openspec/changes/<feature>/tasks.md

Closes task T<id>."

# 5. Update assignment status
# Edit .agent-assignments.yaml: status=review, pr=<url>
git add openspec/changes/<feature>/.agent-assignments.yaml
git commit -m "chore: T<id> ready for review"
git push
```

---

## 10. Troubleshooting

| Issue | Solution |
|-------|----------|
| Port already in use | Another agent's service running. Check `lsof -i :<port>` and stop their tmux session. |
| Firebase emulator won't start | Ensure unique `--project demo-beelog-<your-name>` and ports. Delete `./emulator-data` if corrupted. |
| `elm-test` fails with module errors | Run `npm ci` in your worktree. Ensure `elm.json` points to correct `src` dirs. |
| Playwright tests fail | Verify your Vite server is running on correct port. Check `--baseURL` matches. |
| Git rebase conflicts | Only edit files in your task scope. Coordinate with other agent if shared spec files conflict. |
| Node modules issues | `rm -rf node_modules && npm ci` in your worktree. |

---

## 11. Quick Reference Card

```bash
# Start my environment
./scripts/start-agent.sh <my-name>

# Claim task T<id>
git checkout -b feature/<my-name>-T<id>-<title>
# Edit .agent-assignments.yaml -> status: in_progress

# Run tests
make elm_test                    # Unit tests
npx playwright test --baseURL=http://localhost:5174  # E2E
FIRESTORE_EMULATOR_HOST=localhost:8081 make rules_test  # Rules

# Daily sync
git fetch origin && git rebase origin/main

# Finish task
make test_all
git push origin feature/<my-name>-T<id>-<title>
gh pr create --title "T<id>: <title>" --body "Closes task T<id>."
# Update .agent-assignments.yaml -> status: review, pr: <url>
```

---

## 12. Communication Between Agents

- **No direct communication needed** - work is partitioned by task
- **Shared context** = OpenSpec files (`design.md`, `specs/`, `tasks.md`)
- **Coordination** = `.agent-assignments.yaml` (single source of truth)
- **Integration** = PR reviews (GitHub)
- **Conflict prevention** = Each agent owns distinct implementation files per task breakdown

---

## 13. Firebase environments & deployment

Dwa środowiska Firebase:
- **dev** (`beelog-4ec14`): `VITE_FIREBASE_ENV=dev`, domyślne. Agent może deployować dev po przetestowaniu feature na自己的 branchu: `make deploy-dev`.
- **prod** (`bee-log-prod`): `VITE_FIREBASE_ENV=prod`. Wdrażany automatycznie tylko po merge PR do `main` przez GitHub Actions workflow `deploy-prod.yml` (requires `FIREBASE_SERVICE_ACCOUNT_PROD` secret). Agent nie deployuje na prod ręcznie.

Make targets:
- `make build-dev` — buduje z `VITE_FIREBASE_ENV=dev`
- `make build-prod` — buduje z `VITE_FIREBASE_ENV=prod`
- `make deploy-dev` — testy + build dev + `firebase deploy --project beelog-4ec14`
- `make deploy-prod` — testy + build prod + `firebase deploy --project bee-log-prod`

## 14. Branch & PR rules

- `feature/<agent>-T<id>-<tytul>` dla każdego taska z openspec.
- Nie commituj bezpośrednio na `main`. Wszystko przez PR.
- Merge PR do `main` uruchamia `deploy-prod.yml` — kod z prod zawsze na `main`.

---

**Remember:** You are one of several agents working in parallel. Stay in your task lane, run tests against your isolated ports, and communicate via the shared OpenSpec artifacts and PR reviews.