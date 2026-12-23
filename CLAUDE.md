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
- **No band-aid comments:** do not add code comments to explain what code does or to justify workarounds. Make the code self-evident instead. Exception: mark a deliberate shortcut that has a known limit with `shortcut: <limit>, <when to upgrade>`.
- **No silent suppressions:** never add `eslint-disable`, `@ts-ignore`, `@ts-expect-error`, or `any` to silence errors unless explicitly approved.
- **Conventions:** write all code identifiers, commit messages, and documentation in English, unless the project already uses another convention. Use Conventional Commits (`feat:`, `fix:`, `refactor:`, `test:`, `chore:`).
- **Eliminate recurring friction:** when a mistake or workaround pattern repeats, fix the root cause in order of leverage: (1) architecture/types → (2) lint rule or test → (3) on-demand skill.

## 4. Multi-Model Routing: Claude + Gemini (T3 Code)
- **Goal:** spend Claude on judgment and Gemini on volume, so neither quota is wasted on work the other does as well for less.
- **One agent by default.** The main thread plans, edits the code it already has in context, and makes the final call. Delegate when a row below fits and the piece is big enough to repay a cold start; a small lookup or edit costs more to delegate than to do.

| Work | Model |
|------|-------|
| Architecture, API/schema/type contracts, subtle refactors, root-cause debugging, judging review findings | Claude, main thread |
| Searches within one repo, noisy command output | `explorer` (Haiku) |
| High-volume reading: mapping large or multiple repos, long logs, document sets | Gemini Hydrogen (`gemini-4-hydrogen`) |
| High-volume writing from a settled spec: boilerplate, repetitive migrations | Gemini Hydrogen (`gemini-4-hydrogen`) |
| Visual and browser checks of UI, second opinion on a risky design | Gemini Neon (`gemini-4-neon`) |

- **Reaching Gemini:** use `delegate_task` with provider `antigravity`. Do not use Gemini Carbon or Antigravity's Claude models.
- **Briefs are self-contained:** give the goal, absolute paths, constraints, the check to run and the output wanted (findings as `path:line`, not file dumps). Put no secrets in a brief, and tell the child not to read `.env*`, `*.pem`, `*.key`, `~/.ssh` or `~/.aws`.
- **Independent review:** for changes that touch security, risk data loss, or span many files, send the `git diff` and verification evidence to a clean context on the provider that did not write the code (Gemini Neon for Claude's work, Claude for Gemini's), falling back to `auditor`. Ask for real bugs and tautological tests. Other changes need no second reviewer.
- **Parallel work:** only for independent pieces, each in its own Git worktree. Never edit the same directory concurrently.
- **Quota fallback:** if a provider hits a rate limit, hand the Finish Condition and a `git status`/`git diff` summary to the other one, and say that you switched.
- **Max depth 1:** subagents must never spawn nested subagents.

## 5. Planning, Reviews & Hygiene
- **Prototype over abstract plans:** validate uncertain designs with a small, disposable prototype in an isolated worktree instead of debating long plan documents.
- **Clean up artifacts:** delete temporary plan files, scratch scripts, or debug logs before finalizing.
- **Small, ordered PRs:** break large features into narrow, independently verifiable PRs with concrete verification evidence in the description.
- **Skeptical review triage:** verify whether each automated or human review finding is a real defect before applying changes.
