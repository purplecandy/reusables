# reusables

Shared workflows, actions, agent prompts and guides for the purplecandy and ampliflare repos.

## Index

| Item | What it does |
|---|---|
| `.github/workflows/agent-review.yml` | Reviews a pull request with one or more OpenCode Go reviewers, then approves it when they all pass. |
| `actions/agent-review/` | The script and reviewer prompts behind that workflow. |
| `actions/agent-review/reviewers/` | Reviewer prompts: `code`, `blog`, `ux` and `standards`. The `ux` prompt holds the generic UI and UX rules. `standards` checks a repo's own rules file. |
| `examples/agent-review.yml` | A caller workflow to copy into a repo. |
| `.github/workflows/ts-typecheck.yml` | Installs a JavaScript project with pnpm or npm and runs its type check. |
| `examples/ts-typecheck.yml` | A caller workflow for the type check. |
| `scripts/set-secret.sh` | Sets one Actions secret, such as `OPENCODE_API_KEY`, in many repos at once. |
| `skills/windows-store-shots/` | Agent skill for Microsoft Store screenshots made on a Mac. It adds a Windows 11 title bar to window captures. |

## Skills

A skill in `skills/` works in any project once it's linked into your global skills. Run this from the repo root:

```bash
ln -s "$PWD/skills/windows-store-shots" ~/.agents/skills/windows-store-shots
ln -s ~/.agents/skills/windows-store-shots ~/.claude/skills/windows-store-shots
```

## Type check

**What it runs.** The workflow installs the project, then runs its `types:check`, `typecheck` or `type-check` script. A project with none of these gets `tsc --noEmit`.

**Setup.** Copy `examples/ts-typecheck.yml` into `.github/workflows/`. It runs on every PR, whatever the base branch, and on pushes to `main`. It needs no secrets.

- **Package manager.** It finds `pnpm-lock.yaml` or `package-lock.json` in the project folder or the nearest folder above. It installs from there, so a pnpm workspace installs once from its root.
- **Node.** It reads `.nvmrc`, and uses Node 26 when there is none. pnpm comes from `packageManager` in `package.json`.
- **A project in a subfolder.** Add a job with `working-directory`, such as `video`. Each folder gets its own job.

**Inputs.** `working-directory`, `command`, `before`, `node-version`, `pnpm-version`, `submodules` and `runs-on` (default `ubuntu-slim`). `before` runs after install, for example to build a shared package the check imports. An Astro site passes `command: npm run check`.

TypeScript 7 doesn't load `@types/*` on its own. If `node` types go missing, add `"types": ["node"]` to the tsconfig.

## Agent review

**Modes.** Each reviewer runs in one of two modes. Both run on `ubuntu-slim` and post the same kind of review.

- **Diff mode** sends the diff to the model in one call. There is no checkout and nothing to install, so a review takes under a minute. It sees only the changed lines.
- **Agent mode** checks out the PR and runs OpenCode with read-only tools: read, grep, glob and list. It can follow callers, types and tests outside the diff. A review takes a few minutes. Shell, edits and web access are denied, and the GitHub token is kept out of its environment.

**How agent mode reads a PR.** The diff is never trimmed. It's written to `.agent-review/pr.diff`, plus `new.diff` on a follow-up pass. Each file opens with a table of contents giving every changed file's line range, and each line shows its new-file line number. The prompt is in `reviewers/_agent.md`.

- **Size up, then read.** The agent reads the table of contents, works out what kind of change it is, then reads every part that carries behaviour.
- **Specialists.** When a question would change its verdict, the agent starts a read-only `specialist` subagent for it, several in parallel if needed. Each one gets the diff paths, the ranges to read and one question. The agent checks what comes back before keeping it. Specialists can't start their own.
- **Big diffs.** Over 200k characters, the agent is told to read the core files itself and split the rest into areas for specialists.
- **Coverage.** The script tracks which ranges were read, by the agent or handed to a specialist. If parts were skipped, it resumes the session once and lists them. The agent can read them or explain why not.
- **Runner.** A first job counts the changed lines. Up to 1,500, reviewers run on `ubuntu-slim` with a 10-minute agent limit. Above that, they run on `ubuntu-latest` with 45 minutes. Change this with `large-lines` and `large-runner`.

`code`, `ux` and `standards` use agent mode. Every other reviewer uses diff mode. Change the defaults in `DEFAULT_MODES` in `review.mjs`, or set `mode` per call.

**Public repos.** The key never reaches code from outside the repo.

- **Fork PRs get no key from GitHub.** A run on `pull_request` from a fork fails before any model call. Only a `/review` comment from someone with write access runs one with the key.
- **Fork PRs are reviewed in diff mode.** Agent mode would run OpenCode on the fork's checkout with the key, so a fork PR always gets diff mode. Its diff goes to the model as text. The review can't look past the diff, so it may say less.
- **The checkout can't change the agent.** Before OpenCode starts, the script deletes links, `opencode.json`, `.opencode/`, `AGENTS.md`, `CLAUDE.md`, `.claude/` and `.agents/` from the checkout. OpenCode gets its settings as `OPENCODE_CONFIG_CONTENT`, the strongest layer, with project config, Claude Code files and external skills turned off.
- **Rules come from the base branch.** See "Repo rules" below. A fork PR never supplies its own.

**Cost.** Runner time is diff mode under a minute and agent mode about 2 to 5 minutes on a normal PR. The model calls use your OpenCode Go allowance. Each pass shows its cost at list price in its status and review header, such as `$0.016`, specialists included. That's what the call would cost at API rates, counted against the allowance.

**Setup.** Copy `examples/agent-review.yml` into `.github/workflows/`, then give the repo an `OPENCODE_API_KEY` secret. Org secrets cost money on the free plan, so set it per repo with the script. It asks for the key once and sets it everywhere.

```bash
scripts/set-secret.sh OPENCODE_API_KEY ampliflare/gleam-audio purplecandy/other-repo
```

Run it again with every repo to rotate the key. `--check` shows which repos have it and when it was last set.

**Triggers.** The example runs when a PR opens or leaves draft. It waits a minute first, so labels you add right after opening are seen. To ask for another pass:

- **Comment `/review`.** Anyone with write access can do this on an open PR. It works once the workflow is on the default branch, because GitHub runs comment triggers from there.
- **Re-run the workflow.** Use "Re-run all jobs" on the PR's checks. A re-run reviews the PR's current head, not the commit that first triggered it. This works before the workflow is merged too.

You can't request a review from `github-actions[bot]`. GitHub only takes people and teams as requested reviewers.

**Labels.** Two labels change what happens. Create them once per repo.

```bash
gh label create skip-ai-review -c ededed -d "Don't start an AI review on its own"
gh label create bypass-ai-review -c fbca04 -d "AI review checks pass without a review"
```

- **`skip-ai-review`** stops reviews from starting on their own. A `/review` comment still runs one. Removing the label starts a review.
- **`bypass-ai-review`** passes every reviewer status, so required checks pass. Adding it passes them at once, with no review. A `/review` comment still reviews and posts, but the statuses pass and nothing is approved. Removing the label starts a review.

Rename them with the `skip-label` and `bypass-label` inputs, and change the wait with `delay`.

**Passes.** Each pass reviews only the commits since that reviewer's last finished pass, plus its open threads. A rerun with no new commits only re-checks the threads, and skips the model when none are open. The first pass, and any pass after a force push, reviews the whole PR. Comment `/review full` to review the whole PR again.

**Reviewers.** List them in the `reviewers` input. Each one runs as its own job. Use `include` to limit a reviewer to some paths, such as Markdown for `blog`. A reviewer with no matching files skips itself and passes.

**Approval.** Each reviewer sets a commit status, `agent-review/<name>`. It passes when it has no new `P0` or `P1` threads and each of its earlier threads is settled. `P2` never blocks.

- **Earlier threads.** On a rerun, the reviewer reads its own unresolved threads and any replies. A thread is settled when the code now fixes it or a reply gives a sound reason. The reviewer replies "Settled: …" on a thread it accepts, and that reply closes it for later runs. A newer reply from you opens it again. A thread you resolve yourself also counts as settled. GitHub does not let the Actions token resolve threads, so resolving is left to you.
- **Verdict job.** After the reviewers finish, one job approves the PR as `github-actions[bot]` if every reviewer passed at the head commit. If one fails later, it dismisses that approval.
- **Repo setting.** GitHub blocks Actions from approving by default. Turn on "Allow GitHub Actions to create and approve pull requests" in the repo's Actions settings, or the org's for an org repo. Until then the verdict job only logs a warning.
- **Required reviews.** The bot's approval counts toward branch protection's required reviews. Set `approve: false` to keep the statuses without the approval, and mark the statuses as required checks instead.

**Severity.** A finding is rated by how it gets reached, not by how bad it would be.

- **`P0`:** normal use loses data, shows it to the wrong person, moves money wrongly, or breaks the product for everyone.
- **`P1`:** the change's main path hits it. A security hole anyone can trigger is `P1` at least.
- **`P2`:** anything that needs a particular trigger, such as an unusual input, a retry or an outage.

**Where findings go.** Placement follows severity, so only what blocks asks for a reply.

- **`P0` and `P1` on a file** become threads. On a changed line it's an inline comment, elsewhere in a changed file a file comment.
- **`P0` and `P1` with no file**, such as a missing migration or a doubt about the approach, become a section in the review body. They have no thread to settle later, so they're for you to decide and don't block.
- **`P2`** goes in the body's Non-blocking list, one line each with a link.

Each finding states the problem in two or three sentences. A non-obvious fix adds a collapsed "Technical details" block with the affected sites, the required outcome and any open questions. It's one Markdown block, ready to hand to a coding agent. The review body opens with an "Approach" line on whether the change's approach is sound. A review is posted only when there is something new. A clean pass shows as the green status and the approval.

**Repo rules.** Put `.github/reviewers/<name>.md` in a repo to add rules to a reviewer. A file with a new name makes a new reviewer. The repo's `AGENTS.md` is sent as context too. All three are read from the tip of the PR's base branch, so a PR can't change the rules it's reviewed against, and an old PR gets today's rules. A file the PR adds is read from the PR itself, except from a fork.

**A rules file.** For contribution standards, give a reviewer `rules`, the path of a Markdown file in the repo. The `standards` reviewer is made for it, in agent mode on `glm-5.3`:

```json
[{"name": "code"}, {"name": "standards", "rules": "docs/guides/standards.md"}]
```

- **Segments.** Each `## ` heading is a segment, with a `Paths:` line of globs in backticks. Only segments that match a changed file are sent, so a web-only PR never sees the Qt rules. A segment with no `Paths:` line, or `Paths: any`, always applies. Text before the first segment always applies.
- **Rules.** Each rule is a heading: `### W4 · Every part can be turned off · must`. `must` makes a finding `P1`, and `should` makes it `P2`.
- **What a review shows.** It opens with a table of the rules broken, and where. Each finding is titled with its rule, such as `P1 · W4 · Every part can be turned off`, and says how to fix it.

Try a draft before committing it: a dry run with `RULES_LOCAL` reads the rules from a local file.

**Inputs.**

- `reviewers`: JSON list. Default `[{"name":"code"}]`. Each item takes:
  - `name`: prompt name.
  - `model`: OpenCode Go model id, such as `opencode-go/kimi-k3`. Empty uses the reviewer's default. `code` and `standards` use `glm-5.3`, and every other reviewer uses `deepseek-v4.1-flash`. Change the defaults in `DEFAULT_MODELS` in `review.mjs`.
  - `mode`: `diff` or `agent`. Empty uses the reviewer's default.
  - `effort`: reasoning effort. Empty uses the reviewer's default: `high` for `code` and `standards`, `low` for the rest. Change them in `DEFAULT_EFFORT` in `review.mjs`. Without a cap some models think until they run out of tokens.
  - `include`: regex of paths to review. In JSON, write a backslash as `\\`.
  - `rules`: path of a rules file in the repo. See "A rules file" above.
- `approve`: default `true`.
- `pr-number`: defaults to the PR of the event.

Each reviewer item also takes `specialist-model`, the model for its specialists. It defaults to `deepseek-v4.1-flash`, which does the bulk reading cheaply while the reviewer's own model checks what comes back. The workflow also takes `large-lines` (default `1500`), `large-runner` (default `ubuntu-latest`), `skip-label`, `bypass-label`, `delay` (default `60` seconds) and `full`, which reviews the whole PR like `/review full`.

Agent mode also takes `opencode-version` (default `1.19.6`) and `agent-timeout` in seconds. The workflow sets the timeout from the PR's size. These are on the action, not the workflow.

**See the agent's diff file.** This prints what agent mode would read, with no model call:

```bash
GH_TOKEN=$(gh auth token) REPO=owner/name PR_NUMBER=12 node actions/agent-review/review.mjs --print-diff
```

**Local dry run.** This prints the review instead of posting it. For agent mode, add `MODE=agent`, `WORKSPACE` pointing at a checkout of the PR, and `OPENCODE_BIN` if `opencode` is not on your PATH.

```bash
GH_TOKEN=$(gh auth token) OPENCODE_API_KEY=... REPO=owner/name PR_NUMBER=12 DRY_RUN=1 node actions/agent-review/review.mjs
```

## Versions

Callers pin `@v1`. The workflow calls the action at `@v1` too, so move both together when tagging.
