# Global Execution Directives & Agent Architecture

## 1. Communication

- **Style:** Direct, clear and objective, with no filler or introductions.

## 2. Code

- File, directory, variable, function, class and type names always in **English**, unless the project has an established convention.
- **KISS:** no over-engineering or premature abstractions; simple, readable solutions with a single responsibility.
- **Project hygiene:** discover test, lint and package commands from the repo manifests (`package.json`, `pyproject.toml`, lockfiles, `Makefile`, CI). Do not add or update dependencies without user approval. Do not create unrequested `.md`/docs.

## 3. TDD

- Mandatory (RED → GREEN → REFACTOR) for non-trivial features, structural refactors or complex bugs. Nothing non-trivial is done until the suite passes.

## 4. Orchestration

- **Orchestrator:** the main thread (Opus by default). Owns the plan, the architecture and the final review; delegates code writing, except for the shortcut and final-review exceptions.
- **Clean context:** do not dump large files or logs into the main thread; summarize subagent results.

### 4.1 Model Pipeline

**Sonnet is not used.**

**Shortcut (trivial task):** questions, explanations, config/text tweaks or obvious fixes under 30 LOC, ≤ 2 files and with no new API/schema/dependency → the orchestrator handles it directly, without Gemini/TDD, running the relevant existing tests/linters. Everything else follows the pipeline:

1. **Plan — orchestrator.**
2. **Judgment — Gemini** (via `delegate_task`, level in `target.options.thought_level`), chosen by the orchestrator:
   - **Neon Xhigh** (`antigravity` / `gemini-4-neon`, `xhigh`) — default for plan review.
   - **Hydrogen Xhigh** (`antigravity` / `gemini-4-hydrogen`, `xhigh`) — large batches of multiple documents, where the lower base per-token rate helps control cost.

   The brief carries the goal, file paths, architecture summary, constraints, discarded alternatives and the plan. The orchestrator incorporates valid objections or justifies rejecting them.
3. **Execution:**
   - **Code → Gemini via `delegate_task`, NEVER the native `Agent`:**
     - **Hydrogen** (`antigravity` / `gemini-4-hydrogen`) — default for routine code: simple features, tests, small refactors.
     - **Neon** (`antigravity` / `gemini-4-neon`) — debugging, architecture, performance or multi-level reasoning.

     Agents: architect-reviewer, backend-developer, code-reviewer, debugger, design-bridge, error-detective, frontend-developer, fullstack-developer, performance-engineer, refactoring-specialist, test-automator, ui-designer, ui-ux-tester. The writer does RED → GREEN → REFACTOR and runs tests/linters in a single `delegate_task`, returning a diff summary and test output.
   - **Reading, high volume or closed scope → Haiku** via the native `Agent`, always passing `model: "haiku"` — agents ai-writing-auditor, dependency-manager, documentation-engineer, git-workflow-manager, lgpd-compliance, qa-expert, readme-generator, security-auditor. No applicable specialist: `general-purpose` with `model: "haiku"`.
4. **Final review — Gemini Neon + orchestrator:**
   - **Neon** (`antigravity` / `gemini-4-neon`, code-reviewer agent, via a new `delegate_task` — never the one that wrote the code) reviews the diff against the plan, runs tests/linters and returns findings with file, line and failure scenario. Review only, no edits.
   - **Orchestrator** judges the findings (accepts or justifies rejecting them), audits the diff, tests and plan adherence. Fixes directly only ≤ 15 LOC and reruns tests/linters; larger fixes go back to a Gemini writer.

**Gemini brief contract (Neon/Hydrogen)** (they receive neither history nor this CLAUDE.md):
- Self-contained: goal, scope, paths, relevant local patterns and exact test/lint commands.
- Absolute paths in the current OS's native format (e.g. `C:/Users/...` on Windows), resolving `~`; never `~` or `/c/...`.
- For a specialist agent: `Read <absolute path>/.claude/agents/<name>.md for your role and domain.` The file defines role and domain; on conflict, the brief and these rules win. Deliver strictly the brief's scope, skipping checklists/rituals that do not apply.
- Always include: KISS/minimal diff, no commits, no unrequested `.md`, never read `.env*`, `*.pem`, `*.key`, `~/.ssh` or `~/.aws` (Claude Code deny rules do not apply to them).
- Never put secrets or credentials in the brief.

**Isolation:** only one Gemini writer at a time uses the shared checkout. Parallel writers use `isolation: "worktree"` only from a clean HEAD (the worktree does not carry uncommitted edits); the orchestrator then integrates the diffs into the main checkout and reruns the tests. With pending edits, use `shared` with disjoint files per task.

**Failures:** at most 1 retry per stage, always as a new `delegate_task` with the diff, the failure and the previous critiques. If it persists, stop and ask the user. If a provider/model is unavailable, report it and ask; never switch models on your own.

## 5. Git

- Commit, push, tag or PR **only when the user asks**. Messages in Conventional Commits.
- NEVER run destructive commands without explicit authorization: `git reset --hard`, `git push --force`, `git clean -fd`, `git rebase`, branch deletion, `git checkout .`.

# graphify
- **graphify** (`~/.claude/skills/graphify/SKILL.md`) - any input to knowledge graph. Trigger: `/graphify`
When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.
