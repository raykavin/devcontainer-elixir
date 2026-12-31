---
paths:
  - "**/*.ex"
  - "**/*.exs"
  - "mix.lock"
---

# Elixir code rules

Applies to all Elixir code. Project structure and boundaries: `AGENTS.md`.
Processes and supervision: `.claude/rules/otp.md`.

## Functional style

- Data goes in, data comes out. Keep rules in pure functions and push I/O,
  time, randomness and process calls to the callers at the edge.
- Match on shape in function heads and `case`; prefer several small clauses to
  nested conditionals. Assert what must be true (`{:ok, x} = ...`) and handle
  explicitly only what can really happen.
- Chain operations that can fail with `with`. Normalize errors in the called
  functions, not in a long `else`.
- Pipelines start with a value and transform it. A single call needs no pipe.
- Values are immutable: rebinding a variable inside `if` or `Enum.each` does
  not change the outer one. Return the new value.
- Use `Enum` by default, `Stream` for large or unbounded data.
- Structs for domain data (`@enforce_keys` for mandatory fields); plain maps
  at the borders. `map.key` when the key must exist, `map[:key]` when optional.

## Errors

- Expected failures return `{:ok, value}` or `{:error, reason}`, where reason
  is an atom, struct or changeset the caller can match on. Offer a `!` variant
  only when callers need it.
- Raise for bugs and broken invariants. Don't `rescue` to hide them; let the
  supervised process crash (`.claude/rules/otp.md`).
- Never discard an `{:error, _}` silently.

## Modules and documentation

- One module per file, file path matching the module name. A context module is
  the public API of its area; mark internal modules with `@moduledoc false`.
- Public functions carry `@doc` and `@spec`. Use doctests for pure functions.
- Comments explain non-obvious decisions, not what the code does.
- Behaviours define a boundary with more than one implementation or an
  external service. Protocols are for polymorphism over data types. Macros
  only when functions cannot do the job.
- Never create atoms from external input: `String.to_existing_atom/1` or an
  explicit map.

## Logging

- `Logger` with metadata (`Logger.info("order placed", order_id: id)`) over
  interpolated text. Redact personal data and secrets at every level.

## Configuration

- Values that change per environment or deployment are read in
  `config/runtime.exs` with `System.fetch_env!/1` or a validated default.
- `config/config.exs`, `dev.exs`, `test.exs` and `prod.exs` hold build-time
  settings. `Application.compile_env/3` only for those.
- Libraries receive options as arguments instead of reading global config.
- Pass configuration into supervised processes from `application.ex`.

## Dependencies

- Check the standard library, OTP and `mix.exs` before adding a package
  (`.claude/docs/libraries.md`). Justify each addition.
- Development tools use `only: [:dev, :test], runtime: false`.
- `mix.lock` is versioned. Update dependencies in their own change.
