# AGENTS.md

Shared instructions for every AI coding agent working in this repository
(Claude Code, Codex, Cursor, Copilot, ...). Claude Code imports this file from
`CLAUDE.md`; other agents read it directly. Keep tool-specific guidance out of
this file.

## Purpose

Template for Elixir projects: services and APIs, Phoenix and LiveView
applications, distributed systems, event processors, workers, AI agent
platforms, CLIs, libraries and umbrella projects. It provides a single dev
container, project commands, a production image and agent instructions, and
does not choose a framework, database or architecture. A real project is
created by cloning the template, running `make init` on the host and `make new`
in the container; confirm its business purpose in `README.md` before acting.

**Template status.** The repository ships only a Hello World starter
(`mix.exs`, `lib/`, `test/`). `make new` replaces it while its files are
unchanged. When you edit the starter in the template itself, update
`scripts/sh/starter.sha256`. To turn the template into a real project, follow
`.claude/skills/bootstrap-project/SKILL.md`.

## Stack

Elixir 1.20 on Erlang/OTP 29 by default (other pairs through `make
init-project`) · Mix, Hex, rebar3 · ExUnit · Credo · Dialyzer (Dialyxir) ·
Sobelow for Phoenix projects · ElixirLS · `mix release` in a Debian slim image ·
VS Code dev container (Debian, fish shell). Everything else is a project
decision.

## Structure and boundaries

`make new` creates the standard Mix layout. These are defaults for new code;
follow the structure the project already has when it differs.

| Part | Path | Responsibility |
| --- | --- | --- |
| Application | `lib/<app>/application.ex` | Supervision tree: children, order, strategy. |
| Context | `lib/<app>/<context>.ex` | Public API of one business area. Returns `{:ok, _}` or `{:error, reason}`. |
| Internals | `lib/<app>/<context>/` | Pure functions, structs, schemas and queries, private to the context (`@moduledoc false`). |
| Processes | `lib/<app>/<context>/` | GenServers, supervisors and tasks: thin shells over pure functions. |
| Integrations | `lib/<app>/<service>/` | Clients of external systems; a behaviour when more than one implementation exists. |
| Web (optional) | `lib/<app>_web/` | Router, controllers, LiveViews, components. Translates requests to context calls. |
| CLI (optional) | `lib/<app>/cli.ex` | Argument parsing and output. |
| Configuration | `config/`, `config/runtime.exs` | Build-time defaults; runtime values from the environment. |
| Tests | `test/` | Mirrors `lib/`; shared helpers in `test/support/`. |
| Umbrella (optional) | `apps/<app>/` | Each application has the layout above. |

Dependency rules:

- Pure functions do no I/O and start no processes.
- A context calls another one only through its public module.
- The domain never depends on `*_web`. The web layer has no business rules.
- Umbrella applications declare what they use (`in_umbrella: true`), without cycles.
- Every long-lived process is supervised. A process needs a runtime reason.

## Commands

Run inside the dev container from the repository root, except `make init`,
`make build` and `make deploy`, which run on the host.

| Task | Command |
| --- | --- |
| Configure the template (host) | `make init`; one step: `make init-project`, `init-git`, `init-ai`, `init-ruflo` |
| Apply the configuration (container) | `make setup` (run on creation); one step: `make setup-git`, `setup-private`, `setup-elixir`, `setup-shell` |
| Create the project | `make new [TYPE=app\|lib\|umbrella\|phoenix] [NAME=...] [ARGS="..."]` |
| Dependencies | `make deps` · `make deps-update` |
| Compile (warnings as errors) | `make compile` |
| Format / check | `make format` · `make format-check` |
| Tests / coverage | `make test` (`ARGS="path:line"`) · `make coverage` |
| Credo / Dialyzer | `make lint` · `make dialyzer` |
| Dependency and security audit | `make security` |
| All checks | `make check` |
| Run / IEx | `make run` · `make iex` |
| Release / remove build artifacts | `make release` · `make clean` |
| Production image / push (host) | `make build` · `make deploy` |
| Start an AI session | `make ai` |
| Test agent orchestration offline | `make ai-test` (Node.js) |
| Test agent runtime integration | `make ai-test-cli` (Node.js, Git, Claude Code, simulated provider) |
| Repair AI tooling | `make ai-setup` |

## Agent team

Optional named sessions (`make ai-<name>`). Roles are independent of the
project type, except Vega, whose scope follows the project.

| Agent | Role | Scope |
| --- | --- | --- |
| Polaris | Tech Lead | Plans, assigns ownership, integrates, validates. |
| Sirius | Backend Engineer | Contexts, OTP processes, persistence, integrations, JSON APIs, configuration. |
| Vega | Frontend Engineer | LiveViews, components, layouts, HEEx templates, hooks, CSS, interface text, accessibility and their tests. |
| Rigel | QA Engineer | Acceptance criteria, regressions, failure and restart behavior. |
| Nash | Code Reviewer | Read-only review of the integrated diff. |

**Frontend scope.** Vega edits `lib/<app>_web/` (interface modules and
templates), `assets/` and `test/<app>_web/`. Vega does not own contexts,
schemas, migrations, processes or JSON controllers. Router, endpoint, `mix.exs`
and `config/` belong to the coordinator or the one writer named in the plan.
Context functions and routes are agreed before both writers start.

**Without a web interface** Vega works as a second backend writer for adapters,
persistence and integrations, or stays closed. The session detects an
interface by the `lib/<app>_web/components` directory that Phoenix generates;
`AI_VEGA_SCOPE=frontend` or `backend` overrides it.

## Conventions

**Implementation**
- Idiomatic functional Elixir: pattern matching, immutable data, small
  functions, explicit `{:ok, _}` and `{:error, _}` results.
- Before writing cross-cutting code or adding a dependency, check the standard
  library, OTP and `mix.exs` (`.claude/docs/libraries.md`).
- Handle expected failures as values. Let unexpected ones crash under a
  supervisor with a deliberate strategy.
- Log through `Logger` with metadata.

**Configuration**
- Deployment settings are read and validated in `config/runtime.exs`; fail
  fast at boot. New settings are documented in the same change.
- Real values live in the deployment environment or in gitignored files
  (`.devcontainer/.env.local`, `config/*.secret.exs`).

**Security (non-negotiable)**
- Never reimplement authentication, password hashing or CSRF protection.
- Never create atoms, evaluate code or decode terms from untrusted input.
- Never expose secrets in code, logs, docs, examples or responses. If you find
  a real credential anywhere, report its location without reproducing it.
- Redact personal data before logging, at any level.

**Documentation**
- Code, comments, commit messages and versioned docs in English.
- Update `README.md`, `MANUAL.md`, `@doc` and these agent
  instructions in the same change that alters what they describe.

## Rules and references

Read the rule for the area you are about to change before editing it.
Rules are short and mandatory; references hold patterns and rationale.

| Area | Rule | Reference |
| --- | --- | --- |
| Elixir code, errors, logging, config, dependencies | `.claude/rules/elixir.md` | `.claude/docs/libraries.md` |
| Processes, supervision, distribution | `.claude/rules/otp.md` | `.claude/docs/otp-patterns.md` |
| HTTP API, LiveView, components, assets | `.claude/rules/web.md` | `.claude/docs/web-patterns.md`, `.claude/docs/phoenix.md` (when generated) |
| Schemas, queries, migrations | `.claude/rules/database.md` | `.claude/docs/database-patterns.md` |
| Auth, untrusted input, secrets, distribution | `.claude/rules/security.md` | — |
| Tests | `.claude/rules/testing.md` | — |
| Dockerfile, scripts, Makefile, dev container | `.claude/rules/infrastructure.md` | — |

Procedures: `.claude/skills/implement-feature/` (feature workflow),
`.claude/skills/validate/` (definition of done),
`.claude/skills/bootstrap-project/` (template → real project),
`.claude/skills/deploy/` (production image).

## Working agreement

**Sources of truth, in order:** (1) explicit requirements of the task;
(2) public contracts already implemented (module APIs, routes, message formats, DB schema);
(3) this file and `.claude/rules/`; (4) `.claude/docs/`; (5) conventions in
the existing code; (6) general engineering practice. If two sources at the
same level conflict, stop and ask.

**Before coding:** read `README.md`, look for an equivalent implementation in
the repository and in the standard library, and identify which module and
process the change belongs to.
Make the smallest coherent change; report unrelated improvements instead of
making them.

**Delegation:** Keep routine changes direct. For parallel work assign exact
disjoint paths, check the baseline of each isolated checkout and inspect
all changes before integrating. Hand off accepted results in dependency
order. The coordinator remains responsible for combined validation. Run
`make ai-test` when changing orchestration behavior and distinguish offline
tests from provider calls.

**Definition of done:**
1. `make check` passes (format, compile, Credo, tests, Dialyzer, security). If
   a step cannot run, say so explicitly; never claim it passed.
2. New or changed behavior has tests (see `.claude/rules/testing.md`).
3. Public contracts are preserved, or the break was explicitly approved.
4. Documentation is updated.
5. The final report states what changed, why, and how it was validated.

**Ask for explicit approval before:**
- Incompatible API changes (response format, removed/renamed fields, HTTP verbs).
- Changing the authentication/authorization mechanism.
- Migrations that drop/rename columns or tables, or `ALTER` tables with real data.
- Deleting relevant files or modules.
- Changing framework, database or structural technology (Phoenix, Ecto, ...).
- High-impact dependencies (web framework, database, message broker).
- Splitting or merging umbrella applications, or introducing node distribution.
- Changes to the production build/deploy pipeline.
- Removing tests or reducing coverage.
- Broad changes outside the requested scope.

**Never:**
- Invent requirements or architectural decisions.
- Reimplement something the standard library, OTP or a present dependency provides.
- Skip hooks (`--no-verify`) or disable static analysis or tests to make a task pass.
- Delete the persistent caches `~/.mix`, `~/.hex` (archives, PLTs, packages) or
  `~/.claude` (Claude Code credentials, settings and plugins).
