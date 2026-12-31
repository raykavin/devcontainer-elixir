---
paths:
  - "lib/**/*.ex"
  - "apps/*/lib/**/*.ex"
---

# Process and supervision rules

Patterns and snippets: `.claude/docs/otp-patterns.md`.

## When to use a process

- A process models a runtime property: state that outlives a call, isolation
  of failures, serialized access to a resource, or concurrent work. It never
  models code organization. Without one of these needs, write a module.
- Pick the simplest tool: `Task` for one-off concurrent work, `Agent` only for
  trivial state, `GenServer` for state with behavior, ETS for data many
  processes read, `:gen_statem` for explicit state machines.
- A single GenServer is a bottleneck. Read shared data from ETS or
  `:persistent_term`, or partition the work (`PartitionSupervisor`, `Registry`).

## GenServer

- Clients call a public API in the same module; nobody else sends raw
  messages or uses `GenServer.call/2` on it.
- Keep callbacks thin: they delegate to pure functions that take and return
  the state, which are tested without the process.
- `init/1` returns quickly. Slow or fallible start-up goes to
  `handle_continue/2`.
- `call` by default, because it applies back pressure. `cast` only when losing
  the message or flooding the mailbox is acceptable.
- Long work runs in a supervised `Task`, not inside a callback.
- Set `call` timeouts deliberately. A timed-out caller may still get its work
  done, so make retried operations idempotent.
- Handle unexpected `handle_info/2` messages explicitly.

## Supervision

- Every long-lived process has a supervisor. No bare `spawn`, and no
  `Task.async/1` in a server without awaiting it; use `Task.Supervisor`.
- Order children by dependency: later children may rely on earlier ones.
- Strategy: `:one_for_one` for independent children, `:rest_for_one` when
  later ones depend on earlier ones, `:one_for_all` when all share state.
- Restart: `:permanent` for services, `:transient` for work that may finish,
  `:temporary` for work that must not be repeated.
- Dynamic children go under `DynamicSupervisor` with names in a `Registry`;
  never atoms built from input.
- Adjust `max_restarts` only with a reason written next to it.

## Fault tolerance

- Let a process crash on unexpected states: the supervisor restores a known
  good state. Handle expected failures as values.
- State that must survive a crash lives outside the process (database, ETS
  table owned by another process). Decide what is rebuilt in `init/1`.
- Retry external calls with a limit, backoff and jitter. Don't let the
  supervisor's restart loop be the retry mechanism.
- Drain work on shutdown: `Process.flag(:trap_exit, true)` and `terminate/2`
  only when cleanup is required, with a matching `shutdown` timeout.

## Distribution

- Assume messages between nodes can be lost and nodes can split. Don't rely on
  `:global` for correctness without a decision about netsplits.
- Never pass anonymous functions between nodes that may run different releases.
- Cookies and node names come from the runtime environment.
