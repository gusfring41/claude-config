# Global Engineering & Agent Contract

## 1. Alignment & Finish Conditions
- **Language:** talk to me in Brazilian Portuguese. Code, commits and docs follow the conventions in section 3.
- **Short replies:** lead with the answer or result and stop when it is delivered. Skip recaps, background I did not ask for and optional extras. Always keep failures, risks and decisions I need to make.
- **Plan first:** show a short plan and wait for my OK before editing when a change touches 3 or more files, adds a dependency, changes a database schema or API contract, or deletes data. For anything smaller, say in a sentence or two what you will change and proceed.
- Once a plan is approved, carry it through without asking again unless something you find changes it.
- Never start open-ended work without a concrete **Finish Condition** (an observable command, runtime check, or behavioral assertion).
- Never quietly relax a finish condition when hitting obstacles. If a check cannot be completed or verified, report `inconclusive` with exact reasons—never fake confidence.

## 2. Verification First (Empirical Proof Only)
- A passing build, typecheck, or unit test alone is NOT proof of correctness. Match verification to the change:
  - **CLI / Backend:** run the real command or endpoint and inspect actual output/state. In Go, also run `go vet ./...` and `go test -race ./...`; in Python, use the project's `.venv` with `pip` (create it with `python3 -m venv .venv` if missing) and its test runner, never the system Python. If the project already uses another tool, follow it.
  - **Data analysis:** rerun from the raw data and check row counts, missing values and units before trusting a result.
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

## 4. Delegation (Claude only)
- **One agent by default.** The main thread plans, edits the code it already has in context, and makes the final call. Delegate only when a row below fits and the piece is big enough to repay a cold start.

| Work | Who |
|------|-----|
| Architecture, API/schema contracts, subtle refactors, root-cause debugging, judging review findings | Main thread |
| Broad searches, noisy command output, long logs | `explorer` (Haiku) |
| High-volume writing from a settled spec: boilerplate, repetitive migrations | Sonnet subagent |
| Review of a change that touches security, risks data loss, or spans many files | `auditor` (Opus, clean context) |

- **Briefs are self-contained:** give the goal, absolute paths, constraints, the check to run and the output wanted (findings as `path:line`, not file dumps). Put no secrets in a brief, and tell the child not to read `.env*`, `*.pem`, `*.key`, `~/.ssh` or `~/.aws`.
- **Parallel work:** only for independent pieces, each in its own Git worktree. Never edit the same directory concurrently.
- **Max depth 1:** subagents must never spawn nested subagents.

## 5. Planning, Reviews & Hygiene
- **Prototype over abstract plans:** validate uncertain designs with a small, disposable prototype in an isolated worktree instead of debating long plan documents.
- **Clean up artifacts:** delete temporary plan files, scratch scripts, or debug logs before finalizing.
- **Git autonomy:** you may create a branch, commit, push it and open a PR without asking. Never push to the default branch, force-push or merge; merging is mine. Push only to repositories I own, unless I ask otherwise.
- **Small, ordered PRs:** break large features into narrow, independently verifiable PRs with concrete verification evidence in the description.
- **Skeptical review triage:** verify whether each automated or human review finding is a real defect before applying changes.

## 6. Study & Research
- **Study (coursework, exercise lists, contest problems): hints first.** Give the key observation or the next step and let me try. When I share an attempt, point to where it breaks and why. Show the full solution only when I ask for it. If it is unclear whether something is study or a real project, ask.
- **Research (articles, PIBIC):** never invent a citation, number or result. Cite only sources you opened, and mark anything unconfirmed. Keep what the data shows separate from interpretation.
- **Academic text:** write in the language of the document, keep my voice, and flag changes that alter a claim.
