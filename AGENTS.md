# reusables

This repo is public. Keep secrets, personal notes and project-private rules out of it.

- Reusable workflows must sit flat in `.github/workflows/`. Prefix them by language or purpose, such as `ts-typecheck.yml`.
- Scripts run on `ubuntu-slim` with the tools it ships: Node 24, `gh`, `jq`. Add no dependencies.
- Reviewer prompts live in `actions/agent-review/reviewers/`. `_base.md` holds the output format every reviewer shares. `_agent.md` is the agent-mode workflow and `_specialist.md` the specialist subagent's prompt.
- Update the index in `README.md` when you add an item.
- Test a reviewer with `DRY_RUN=1` before tagging. See `README.md`.
