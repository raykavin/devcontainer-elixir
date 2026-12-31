---
paths:
  - "**/repo.ex"
  - "**/priv/repo/**"
  - "**/priv/*/migrations/**"
  - "**/schemas/**"
  - "**/*_schema.ex"
---

# Persistence rules

Only for projects with a database. Written for Ecto, the usual choice; the
template does not install it. Read it before writing a schema, changeset or
query in any context module. Patterns: `.claude/docs/database-patterns.md`.

## Schemas and changesets

- Schemas and queries belong to the context that owns the table. Other
  contexts use its public functions, not its schemas or `Repo`.
- Cast only the fields a caller may set. Server-side fields (owner, role,
  status) are put explicitly, never cast from external input.
- Back uniqueness and references with database constraints and the matching
  `unique_constraint/3` or `foreign_key_constraint/3`; a validation alone races.
- One changeset function per operation when their rules differ.

## Migrations

- Never edit a migration that has already been applied; create a new one.
- Dropping or renaming columns or tables, or changing types on tables that may
  hold real data, requires explicit human approval.
- Migrations don't call application code: schemas change, migrations don't.
- Large tables: create indexes concurrently, and add constraints in steps.
- Releases run migrations through a dedicated module and command, since Mix is
  not available there. Don't run them implicitly at boot without a decision.

## Queries and transactions

- Multi-step writes run in one transaction (`Ecto.Multi` or
  `Repo.transact/2`). No external calls inside it.
- Preload what the caller needs; never query inside a loop.
- Bound every list. Prefer keyset pagination for large or growing tables.
- Interpolate values with `^`. Never build `fragment/1` or raw SQL from input.
- Idempotent inserts use a unique index with `on_conflict`.
