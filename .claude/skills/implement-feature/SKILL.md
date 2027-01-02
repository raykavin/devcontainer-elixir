---
name: implement-feature
description: Workflow for implementing or changing a feature in this Elixir project, from requirement to validated, documented change (domain, processes, persistence, web layer, tests, docs). Use when asked to add or change domain logic, a process or worker, an endpoint, a LiveView, a schema or an external integration.
argument-hint: "[feature or change description]"
---

# Implement a feature

Feature: $ARGUMENTS

State acceptance criteria and how each will be checked. Include one failure
case where relevant. Reuse the existing specification. At delivery, map
each criterion to evidence or an explicitly missing check.

Work through the steps in order. Architecture and layer rules are in
`AGENTS.md`; read the rule file of each area before editing it.

In the main session, use `/orchestrate` when the user requests agent
coordination or the feature has useful independent scopes. Keep these
feature steps as the acceptance checklist for every delegated part. A
worker follows only its assigned steps and never invokes orchestration;
the main session owns integration, independent review and final validation.
Keep small or tightly coupled changes direct.

## 1. Understand the expected behavior

- Re-read the requirement. If an ambiguity would change the implementation
  (HTTP verb, response shape, need for a transaction, permission name), ask
  before writing code.
- Decide where the change belongs: a pure module (rule), a context's public
  API (operation), a supervised process (state, concurrency, isolation), the
  web layer (HTTP or interface contract) or an integration module.

For complex or cross-context changes, use plan mode or ECC planning when
available and useful, not both by default. For simple changes, proceed
directly. Apply only layers relevant to the actual project; do not add
web, persistence or process scaffolding to a library, CLI or worker unless
required.

## 2. Identify affected contracts

- Existing route (request/response shape, status code, verb)? A break needs
  approval (`AGENTS.md`, "Ask for explicit approval before").
- Public functions, structs, message formats or telemetry events used by other
  contexts, applications or nodes? Keep them compatible.
- Database schema? Follow `.claude/rules/database.md`.
- Contract consumed by another service (webhook payload, integration
  format)? Treat it as cross-service and be explicit about compatibility.

## 3. Find existing examples and building blocks

- Search the repository for a similar implementation first.
- Check the standard library, OTP and the packages in `mix.exs` before
  creating any helper (`.claude/docs/libraries.md`).
- Apply Ponytail guidance when enabled. Introduce behaviours, macros and
  processes only for concrete needs.

## 4. Domain

- Rules go in pure functions that return `{:ok, _}` or `{:error, reason}`.
- The context module exposes the operation; internal modules stay
  `@moduledoc false`.

## 5. Processes

- Decide whether a process is needed at all (`.claude/rules/otp.md`).
- If so, define its supervisor, restart type, strategy, child order, what is
  lost in a crash and how it is rebuilt.

## 6. Security and persistence

- New entry point (route, LiveView event, channel, job, message from outside):
  authentication, an operation-specific authorization and input validation.
  Rules: `.claude/rules/security.md`.
- Never log sensitive data unredacted.
- Schema changes through a new migration; multi-step writes in a transaction.

## 7. Implement the smallest coherent change

Typical order, using only the steps the feature needs:

1. Structs, schemas and pure functions, with their tests.
2. Migration and queries.
3. Context functions.
4. Processes and their place in the supervision tree.
5. Integrations behind a behaviour when tests need a substitute.
6. Web layer: route, controller or LiveView, components.
7. Settings in `config/runtime.exs`.

With a web interface, steps 1 to 5 belong to Sirius and the interface part of
step 6 to Vega; agree on the context functions and routes first.

Don't refactor unrelated code; list improvement opportunities in the report.

## 8. Tests

Follow `.claude/rules/testing.md`: domain function → happy path and business
error; process → API and crash behavior; endpoint → unauthorized, success,
invalid, missing; LiveView → main and rejected events.

## 9. Validate and document

- Select native reviewers using the risk criteria in `CLAUDE.md`.
  Delegate `code-reviewer` for substantial implementation and
  `security-auditor` for security-sensitive changes, even small ones.
  Run independent reviews in parallel when useful. Use Ponytail or ECC
  only for concrete gaps. Consolidate findings and fix in-scope issues
  subject to approval gates before final validation.
- Run `/validate`. Repeat affected checks if further edits invalidate their
  results.
- Update `README.md` sections (architecture, configuration, API), `@doc` and the
  agent instructions if the change alters what they describe.

## 10. Report

State what changed (files, processes, routes, schema), why, the decisions you made (supervision,
transaction boundaries, contracts) and why, remaining risks, and
the validation commands with their results, including skipped or failed
steps. Confirm that any approval-gated operation was approved before it ran.
