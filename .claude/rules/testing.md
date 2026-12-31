---
paths:
  - "test/**"
  - "apps/*/test/**"
---

# Testing rules

## Commands

- `make check` runs formatting, compilation, Credo, tests, Dialyzer and the
  security audit. During development: `mix test path/to/file_test.exs:LINE`,
  `mix test --failed`, `mix test --stale`.
- If a step can't run (tool missing, no network), say so in the report.
  Never remove or weaken a test to make validation pass.

## Style

- ExUnit. `describe "function/arity"` blocks and test names that state the
  behavior they protect, not the implementation.
- `async: true` unless the test touches global state (application env, named
  processes, a shared database without sandbox).
- Assert with pattern matching (`assert {:ok, %User{name: "Ana"}} = ...`).
- Doctests for pure functions; property tests with StreamData only when the
  project already uses it or the input space justifies it.

## Processes

- Start processes with `start_supervised!/1`, so each test stops its own.
- Synchronize with messages, never with `Process.sleep/1`: `assert_receive`,
  `Process.monitor/1` and `:DOWN`, or a `call` that flushes the mailbox.
- Give each test its own process name (or pass the pid) to stay async.
- Test the pure state functions directly; test the process for its API,
  crash and restart behavior.
- Capture expected crashes with `ExUnit.CaptureLog`.

## Test doubles, in order of preference

1. Real collaborators and pure functions.
2. A small hand-written module implementing the behaviour, passed as an
   argument or option (`.claude/commands/add-mock.md`).
3. Mox, when the project already uses it. Adding it needs approval.

Never patch modules globally.

## Required tests by change type

- HTTP endpoint: unauthorized or forbidden, success, invalid input, missing
  resource when applicable.
- LiveView: render, main events, a rejected event, and an error state, selected
  by DOM id instead of raw HTML.
- Domain function: happy path and at least one business error.
- Process: API behavior, and state after a crash when it matters.
- Schema change: migrations apply cleanly on an empty database and roll back.

## Coverage

- No minimum threshold unless a task asks for one. `mix test --cover` fails
  under 90% by default; `make new` sets the threshold to 0 in `mix.exs`. An
  application added to an umbrella by hand needs the same `test_coverage` entry.
