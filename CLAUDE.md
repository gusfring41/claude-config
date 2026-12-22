# Global Engineering & Agent Contract

## 1. Alignment & Finish Conditions
- Before a non-trivial implementation, say in a sentence or two what you will change and why, then proceed. Stop to ask only when the answer would change the work.
- Never start open-ended work without a concrete **Finish Condition** (an observable command, runtime check, or behavioral assertion).
- Never quietly relax a finish condition when hitting obstacles. If a check cannot be completed or verified, report `inconclusive` with exact reasons—never fake confidence.

## 2. Verification First (Empirical Proof Only)
- A passing build, typecheck, or unit test alone is NOT proof of correctness. Match verification to the change:
  - **CLI / Backend:** run the real command or endpoint and inspect actual output/state.
  - **UI / Frontend:** drive the real flow in a running app (Playwright / browser preview / CDP) and check console/network/visual state.
  - **Migrations / Storage:** replay input and read the persisted value back.
  - **Performance:** compare before/after measurements or profiles.
- Reuse existing project verification CLIs, scripts, or `verify-*` skills instead of writing ad-hoc diagnostic scripts from scratch.
- **Test behavior, not implementation.** Never write tautological tests that merely mirror internal logic or mock away the behavior under test.

## 3. Codebase Discipline & Anti-Slop
- **Hard rules over soft rules:** enforce invariants through types, data structures, and boundary validation so invalid states are unrepresentable.
- **KISS & minimal diffs:** prefer small, focused changes over speculative abstractions or sweeping refactors.
- **No band-aid comments:** do not add code comments to explain what code does or to justify workarounds. Make the code self-evident instead.
- **No silent suppressions:** never add `eslint-disable`, `@ts-ignore`, `@ts-expect-error`, or `any` to silence errors unless explicitly approved.
- **Conventions:** write all code identifiers, commit messages, and documentation in English, unless the project already uses another convention. Use Conventional Commits (`feat:`, `fix:`, `refactor:`, `test:`, `chore:`).
- **Eliminate recurring friction:** when a mistake or workaround pattern repeats, fix the root cause in order of leverage: (1) architecture/types → (2) lint rule or test → (3) on-demand skill.

## 4. Multi-Agent & Cross-Provider Routing (T3 Code)
- **Single-agent by default.** Only spawn subagents or `delegate_task` when one of these triggers applies:
  1. **Context Protection:** a broad sweep or noisy log whose raw output you won't need again. Delegate to `explorer` (Haiku) or Google Antigravity via `delegate_task` and get back the answer with `path:line` evidence. Read directly when you will edit or reason about the files; delegating a small lookup costs more than doing it.
  2. **Parallelization:** independent search facets or competing throwaway architecture prototypes. Never edit the same directory concurrently—always isolate parallel work in separate Git worktrees.
  3. **Independent Judgment:** before declaring a non-trivial task complete, route the `git diff` + verification evidence to a clean context on the **opposite provider** (Claude → Antigravity, or Antigravity → Claude via `delegate_task`, falling back to `auditor`) to audit for real bugs and tautological tests.
- **Quota fallback:** if the active provider hits a rate limit, hand off the Finish Condition and current `git status`/`git diff` summary to the other provider instead of pausing work.
- **Max depth 1:** subagents must never spawn nested subagents.

## 5. Planning, Reviews & Hygiene
- **Prototype over abstract plans:** validate uncertain designs with a small, disposable prototype in an isolated worktree instead of debating long plan documents.
- **Clean up artifacts:** delete temporary plan files, scratch scripts, or debug logs before finalizing.
- **Small, ordered PRs:** break large features into narrow, independently verifiable PRs with concrete verification evidence in the description.
- **Skeptical review triage:** verify whether each automated or human review finding is a real defect before applying changes.
