---
name: create-verification-skill
description: Bootstrap a project-local `verify-<app>` skill that launches, health-checks, drives and tears down the real app so changes can be proven empirically.
disable-model-invocation: true
---

# Create a verification skill

Goal: a `.claude/skills/verify-<app>/SKILL.md` in the target repo that any agent can follow to prove a change works in the running app, not just in tests.

## 1. Discover (read, don't guess)
- Manifests and scripts: `package.json`, `pyproject.toml`, `Makefile`, `docker-compose*`, CI workflows.
- Entry points, ports, required env var **names** (never read `.env*` values), seed/fixture commands.
- Existing verification tooling (Playwright, e2e scripts, CLIs, health endpoints). Reuse it.

## 2. Write the skill with exactly these sections

````markdown
---
name: verify-<app>
description: Launch and drive <app> to verify a change empirically.
---

## Launch
Exact command(s), working directory, expected ready signal (log line or URL).

## Doctor
Commands that prove the app is healthy (health endpoint, DB reachable, migrations applied). Each with expected output.

## Drive
How to exercise behavior: CLI invocation, `curl` against endpoints, or Playwright/browser steps for UI. Include how to read console/network/DB state.

## Feature Map
| Area | Entry (route/command/file) | How to verify | Expected evidence |
|------|----------------------------|---------------|-------------------|

## Evidence
What to capture as proof: command output, response body, screenshot path, persisted row. Report `inconclusive` with the reason if any step can't run.

## Cleanup
Stop processes, remove temp data/containers, restore state.
````

## 3. Prove the skill itself
Run Launch → Doctor → one Drive flow → Cleanup end to end. Fix every step that fails before finishing. Report the commands run and their output.
