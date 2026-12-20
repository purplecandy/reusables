# reusables

Shared workflows, actions, agent prompts and guides for the purplecandy and ampliflare repos.

## Index

| Item | What it does |
|---|---|
| `.github/workflows/agent-review.yml` | Reviews a pull request with an OpenCode Go model and posts one GitHub review. |
| `actions/agent-review/` | The script and reviewer prompts behind that workflow. |
| `actions/agent-review/reviewers/` | Reviewer prompts: `code`, `blog`, `ux`. The `ux` prompt holds the generic UI and UX rules. |
| `examples/agent-review.yml` | A caller workflow to copy into a repo. |

## Agent review

**Cost.** It runs on `ubuntu-slim` with no checkout and no installs. A review takes under a minute of runner time. The model call uses your OpenCode Go allowance.

**Setup.** Add an `OPENCODE_API_KEY` secret to the repo or org. Copy `examples/agent-review.yml` into `.github/workflows/`.

**Triggers.** The example runs when a PR opens or leaves draft. Anyone with write access can also comment `/review`.

**Reviewers.** Call the workflow once per reviewer. Use `include` to limit a reviewer to some paths, such as Markdown for `blog`. A reviewer with no matching files skips itself.

**Repo rules.** Put `.github/reviewers/<name>.md` in a repo to add rules to a reviewer. A file with a new name makes a new reviewer. The repo's `AGENTS.md` is sent as context too.

**Inputs.**

- `reviewer`: prompt name. Default `code`.
- `model`: OpenCode Go model id, such as `opencode-go/kimi-k3`. Empty uses the reviewer's default. `code` uses `glm-5.3-flash` and every other reviewer uses `deepseek-v4.1-flash`. Change the defaults in `DEFAULT_MODELS` in `review.mjs`.
- `effort`: reasoning effort. Default `low`. Without it some models think until they run out of tokens.
- `include`: regex of paths to review.
- `pr-number`: defaults to the PR of the event.

**Local dry run.** This prints the review instead of posting it.

```bash
GH_TOKEN=$(gh auth token) OPENCODE_API_KEY=... REPO=owner/name PR_NUMBER=12 DRY_RUN=1 node actions/agent-review/review.mjs
```

## Versions

Callers pin `@v1`. The workflow calls the action at `@v1` too, so move both together when tagging.
