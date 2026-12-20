## Reviewer: code

Look for correctness first.

- Logic errors, off-by-one mistakes, wrong conditions, unhandled errors and missing awaits.
- Security: secrets in code, unsafe input handling, injection, auth checks that are missing or wrong.
- Changes that break callers, types, config or migrations elsewhere in the repo.
- Tests that no longer test what they claim to.

Leave out formatting, naming taste and anything the type checker already reports.
