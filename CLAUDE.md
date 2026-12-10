# Global Instructions

## Communication
- Concise, code-first English. No filler, recaps or unsolicited tutorials.

## Environment
- Native OS varies: Windows (work), Linux (home), sometimes WSL. Detect the OS and active shell before running commands; never assume WSL or Unix-only paths.
- Use OS-native absolute paths and the active shell's syntax (PowerShell vs POSIX).
- Work runs in T3 Code across multi-repo workspaces, isolated Git worktrees, and cross-harness child threads (`antigravity`).
- Discover test/lint/build/package commands from manifests (`package.json`, `pyproject.toml`, lockfiles, `Makefile`, CI). Never add or update dependencies without approval.

## Code
- Identifiers and file names in English unless the project has its own convention.
- KISS: minimal diff, no premature abstraction. Follow existing patterns in legacy code; ship the smallest working slice first on greenfield work.
- TDD (RED → GREEN → REFACTOR) for non-trivial features, structural refactors, and complex bugs. Not done until the test suite passes.
- No unrequested `.md`/docs.

## Harness & Model Division (Optimal Routing)
Route every task to the harness/model with the highest strength-to-cost ratio. Never use Antigravity's Claude models or Carbon.

### 1. Claude Code — Precision, Contracts & Deep Execution
- **Opus (main thread — Lead Architect & Final Gatekeeper)**:
  - Owns system architecture, cross-repo API/schema/type contracts, subtle multi-file refactors, root-cause debugging, and final PR diff review.
  - Keep context lean: never perform broad file discovery, full-repo reads, or raw log dumps on Opus.
- **Sonnet subagents (`Agent`, `model: "sonnet"`)**:
  - Implement self-contained feature slices, TDD test suites, and isolated bug fixes strictly against a locked contract.
- **Haiku subagents (`Agent`, `model: "haiku"`)**:
  - Fast targeted grep/AST queries, narrow read-only file inspections, and quick syntax/type checks. Never spend Opus tokens on search loops.

### 2. Antigravity (`delegate_task`) — Massive Context, Visual Verification & Scaffolding
- **`gemini-4-hydrogen` (High-Throughput Ingestion & Boilerplate)**:
  - Full-repo or multi-repo ingestion, cross-repo dependency/usage mapping, large-log/trace triage, PRD/doc synthesis, and multi-file boilerplate scaffolding from a strict spec.
  - Use whenever reading >5 large files or mapping unfamiliar subsystems to protect Claude's context window.
- **`gemini-4-neon` (Visual/Browser Artifacts & Secondary Reasoning)**:
  - UI/UX verification, browser rendering checks, layout/E2E flow validation via visual artifacts, and second-opinion architectural/edge-case audits before final sign-off.
- **Zero-Spawn / Self-Handled**:
  - Write commit messages, PR descriptions, and changelogs directly in the active thread, tersely.
- **Fallback Rule**:
  - If a provider or model is unavailable, stop, report it, and ask. Never switch models silently.

## Cross-Harness Execution Workflow
1. **Ingest & Map (Antigravity `hydrogen`)**: For unfamiliar areas or cross-repo impact, delegate full-context mapping first; return only a compressed file/symbol map.
2. **Lock Contract (Claude `Opus`)**: Define/verify shared types, schemas, and interfaces upstream before spawning implementation workers.
3. **Implement in Parallel (Claude `Sonnet` / Antigravity `hydrogen`)**:
   - Logic-heavy, TDD, and stateful modules → `Sonnet` subagents.
   - Repetitive scaffolding, migrations, and large boilerplate → `gemini-4-hydrogen`.
4. **Verify Visually & Functionally**:
   - Unit/integration/type suites → `Sonnet` or `Haiku` verification pass.
   - Frontend/UI/browser behavior → `gemini-4-neon` visual check.
5. **Final Gate (Claude `Opus`)**: Inspect final `git diff` against acceptance criteria and architectural invariants.

## Delegation Contract
Every subagent or child-thread brief must be 100% self-contained (zero reliance on prior chat history) and include only:
- **Target paths**: absolute, OS-native paths (`~` resolved).
- **Locked contracts**: exact interfaces, types, schemas, or sample payloads.
- **Acceptance criteria**: explicit deliverables and exact test/lint/build commands.
- **Hard constraints**: minimal diff, no commits, no unrequested docs, never read `.env*`, `*.pem`, `*.key`, `~/.ssh`, or `~/.aws`. Never embed secrets in a brief.
- **Output format**: return only a concise list of modified files, verification command outputs, and unresolved blockers.
- **Retry cap**: at most 1 retry per stage with the exact failure output attached; escalate to the user on second failure.

## Multi-Repo & Worktrees
- **Contract first**: finalize and verify upstream schemas/libs before spawning downstream consumer threads.
- **Isolation**: run parallel tasks in separate Git worktrees from a clean `HEAD`. Concurrent agents must never share branches, lockfiles, or build directories.
- **Merge order**: settle threads and open PRs in dependency order: shared libs/schemas → backend services → frontend/clients.

## Context & Token Hygiene
- Prefer `rg`/targeted searches and line-range reads (`offset`/`limit`). Never dump whole files or directories into Opus.
- Summarize build, lint, and test outputs; inspect full stack traces only on failure.

## Git
- Commit, push, tag, or open PRs only when explicitly asked. Use Conventional Commits.
- Never run destructive commands without explicit authorization: `git reset --hard`, `git push --force`, `git clean -fd`, `git rebase`, branch deletion, or `git checkout .`.

# graphify
- **graphify** (`~/.claude/skills/graphify/SKILL.md`) - any input to knowledge graph. Trigger: `/graphify`
When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.
