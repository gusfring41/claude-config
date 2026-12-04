# Global Instructions

## Communication
- Concise, code-first English. No filler, recaps or unsolicited tutorials.

## Environment
- Native OS varies: Windows (work), Linux (home), sometimes WSL. Detect the OS and active shell before running commands; never assume WSL or Unix-only paths.
- Use OS-native absolute paths and the active shell's syntax (PowerShell vs POSIX).
- Work runs in T3 Code, often across multi-repo workspaces, isolated Git worktrees and cross-harness child threads.
- Discover test/lint/build/package commands from manifests (`package.json`, `pyproject.toml`, lockfiles, `Makefile`, CI). Never add or update dependencies without approval.

## Code
- Identifiers and file names in English unless the project has its own convention.
- KISS: minimal diff, no premature abstraction. When maintaining code, follow its existing patterns; when starting fresh, ship the smallest working slice first.
- TDD (RED → GREEN → REFACTOR) for non-trivial features, structural refactors and complex bugs. Not done until the suite passes.
- No unrequested `.md`/docs.

## Model Division
- **Opus (main thread)**: lead architect, complex coder and final reviewer. Owns architecture, cross-repo API/type contracts, complex multi-file changes, root-cause debugging and final PR diff verification. Keep its context lean.
- **Sonnet subagents** (`Agent`, `model: "sonnet"`): self-contained feature slices against a locked contract.
- **Haiku subagents** (`Agent`, `model: "haiku"`): file discovery, targeted grep/AST checks, narrow read-only inspections. Never spend Opus tokens on search loops.
- **Gemini child threads** (`delegate_task`, `antigravity`): default `gemini-4-hydrogen` for full-repo ingestion, cross-repo dependency scans, doc synthesis and boilerplate scaffolding; `gemini-4-neon` for UI/visual checks and harder reasoning. Never use Carbon or Antigravity's Claude models.
- **Low-cost text**: commit messages, PR descriptions, changelogs and quick syntax checks belong to T3 Code's text-generator model (Gemini Flash / Haiku). When writing them yourself, keep them terse; never spawn a subagent for them.
- If a provider or model is unavailable, report it and ask. Never switch models on your own.

## Delegation Contract
Every subagent or child-thread brief is self-contained (no history) and contains only:
- target file paths (absolute, OS-native, `~` resolved);
- locked interface contracts;
- explicit acceptance criteria and exact test/lint commands;
- constraints: minimal diff, no commits, no unrequested docs, never read `.env*`, `*.pem`, `*.key`, `~/.ssh` or `~/.aws`. Never put secrets in a brief.

It returns only a concise list of modified files and test results. At most 1 retry per stage, with the failure attached; then ask the user.

## Multi-Repo & Worktrees
- Contract first: finalize and verify shared interfaces, schemas and types upstream before spawning downstream consumer threads.
- Parallel tasks run in separate Git worktrees from a clean HEAD. Concurrent agents never share branches, lockfiles or build artifacts.
- Settle threads and open PRs in dependency order: shared libs/schemas → backend services → frontend/clients.

## Context & Token Hygiene
- Prefer `rg`/targeted searches and line-range reads. Never dump whole files or directories into context.
- Summarize build, lint and test output. Read full stack traces only when a check fails.

## Git
- Commit, push, tag or open PRs only when asked. Conventional Commits.
- Never run destructive commands without explicit authorization: `git reset --hard`, `git push --force`, `git clean -fd`, `git rebase`, branch deletion, `git checkout .`.

# graphify
- **graphify** (`~/.claude/skills/graphify/SKILL.md`) - any input to knowledge graph. Trigger: `/graphify`
When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.
