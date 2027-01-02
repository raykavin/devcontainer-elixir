---
name: validate
description: Runs this repository's definition-of-done checks (formatting, compilation with warnings as errors, Credo, ExUnit, Dialyzer, dependency and security audit) and reports the results honestly. Use before declaring any code change complete, or when asked to check, verify or validate the code.
---

# Validate a change

Run each step from the repository root, in order, as separate commands so a
failure is attributable. Continue after a failure only when the remaining
steps still give useful signal. `make check` runs them all and stops at the
first failure.

1. `make format-check`
2. `make compile`
3. `make architecture`
4. `make lint`
5. `make test`
6. `make dialyzer` (the first run builds the PLTs and takes minutes)
7. `make security`
8. If `config/`, `rel/`, `mix.exs` or the supervision tree changed:
   `make release`, then start and stop the release once.

For harness, documentation or orchestration changes also run `make ai-test` and, with Claude Code
installed, `make ai-test-cli` in the repository root.
Report those offline checks separately from authenticated model runs.

## Rules

- Reuse successful checks only if the exact command, scope and relevant
  inputs are unchanged and results are available. Editor or plugin
  diagnostics are not substitutes for required checks.
- A step that can't run (tool missing, no network to fetch packages, no
  database) is reported as **not run** with the reason; never as passed.
- Never delete, skip (`@tag :skip`), weaken a test, or silence Credo, Dialyzer
  or Sobelow to get a green result. Fix the cause, or report the failure.
- Fix only failures caused by the current change. Pre-existing failures are
  reported separately, not fixed silently.
- An intermittent test failure is a failure: rerun it with the printed
  `--seed` and find the race.

## Report format

```
Validation
- format-check    ok | failed (<summary>) | not run (<reason>)
- compile         ...
- architecture    ...
- lint            ...
- test            ... (<n> tests, failures: <names>)
- dialyzer        ...
- security        ...
- release         ... | n/a
```

Then list any remaining definition-of-done items from `AGENTS.md` that are
not satisfied (missing tests, docs, approvals).
