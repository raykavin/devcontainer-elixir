# CLAUDE.md

@AGENTS.md

Use the matching path rules and open detailed references only as needed.
See `MANUAL.md` for the command catalog. Use `/implement-feature` for feature
work, `/validate` for integrated checks and `/diagnose` for local symptoms.
Save unfinished work with `/handoff` on request. Only the user clears the
session. Verify saved state with `/handoff ler` before resuming.

## Subagents (`.claude/agents/`)

Optional named sessions use `/orchestrate sessions` from Polaris. Sirius and
Vega implement in separate worktrees. Vega's scope depends on the project
(`AGENTS.md`, "Agent team"). Rigel tests acceptance criteria.
Nash reviews the integrated diff in a dedicated session or via one native
`code-reviewer` call. This satisfies the general review below. Keep required
specialist reviews. Only the coordinator delegates.

`make ai` runs Sonnet with Opus as its advisor. The main session owns
integration and final validation. Keep simple changes direct. For useful
independent work or explicit coordination use `/orchestrate`. Assign only
disjoint approved paths to `elixir-implementer`, or to `frontend-implementer`
for the interface of a project that has one, in separate worktrees based on
local HEAD. Verify actual worker paths and
revisions before integration. Leave dependent edits in the main checkout
when they need uncommitted inputs. Use `evidence-analyst` for independent
hypotheses. Only explicit mesh and hierarchical requests use `peer-analyst`
and `domain-lead`, respectively. See `.claude/docs/orchestration.md`.

Consult the advisor for a difficult
architecture or contract decision, a recurring error, or an unresolved risk
before delivery.

For a scoped search across files, give `Explore` (Haiku) the question and
relevant paths. Ask for `path:line` references. Handle quick lookups
directly and prefer the `elixir-ls` MCP tools for symbol queries when available. Use each
subagent's configured model when delegating.

Project reviewers are the primary review layer. Select them automatically
after implementation and before final validation, according to risk:

- `code-reviewer` (Sonnet): substantial features, non-trivial fixes,
  cross-context refactors, changed contracts, supervision changes and explicit code reviews.
  Review correctness, architecture, reuse, complexity and tests.
- `security-auditor` (Opus): security-sensitive changes, including
  auth, permissions, inputs, secrets, sensitive data, database queries,
  external integrations, webhooks and security-relevant dependencies.
  Run even for a small change if the risk warrants it.

Trivial changes need only direct inspection and applicable validation.
Explicit review requests take precedence over the automatic scope.
Run independent reviews in parallel when useful, pass the exact scope
and evidence, and reuse findings only while relevant inputs are unchanged.
Native reviewers are read-only and do not delegate recursively. The parent
agent consolidates findings (Critical, Blocking, Should fix, Nit), resolves
in-scope issues subject to approval gates, and validates the final change.
Use Ponytail or ECC specialists only for concrete gaps in native review,
not as a mandatory second review. If delegation is unavailable, inspect
directly and disclose that limitation. Never claim a review ran if it did not.

## Guardrails

Respect `.claude/settings.json` and all hooks. Never work around a refusal.
Report it to the developer. Pre-execution hooks guard caches, local
secrets, Git history and delegation limits. The post-edit hook checks the
edited file when tools are available. Always validate the integrated change.

## MCP servers

- No server is active by default. `.mcp.example.json` documents `elixir-ls`,
  GitHub and Context7; a developer enables them in `.mcp.json` or at local
  scope (`README.md`, "MCP servers").
- When `elixir-ls` is available (pre-approved through
  `enabledMcpjsonServers`), prefer its tools for code intelligence before
  grepping: `find_definition`, `find_implementations`, `get_docs`,
  `get_type_info`, `get_module_dependencies`, `get_environment`. It needs an
  open VS Code window with `elixirLS.mcpEnabled` set to `true`.

## Plugins and add-ons

ECC and the optional add-ons (ponytail, grill-me, caveman, agent-browser,
find-skills) are installed per developer at user scope, and their skills,
agents and hooks are generic. When they conflict with this repository's
`AGENTS.md`, `CLAUDE.md` or `.claude/rules/`, follow the repository.
Suggest skills found with `find-skills`, but install one only after the user
approves, and only globally (`-g`), never into this repository's
`.claude/skills/`.

## Development efficiency

Prefer the smallest correct, readable and maintainable Elixir implementation.
Inspect existing modules, the standard library and OTP before writing
helpers or introducing dependencies. Avoid speculative behaviours, macros,
processes, generic abstractions and unrelated refactoring. Preserve public contracts,
required architectural boundaries, error handling, supervision,
message ordering guarantees, security and meaningful tests.

- **Ponytail:** when enabled, apply its simplicity guidance throughout
  implementation. Full mode is recommended for daily work; lite for complex
  architecture and ultra for focused simplification. Respect the selected
  mode. Use read-only Ponytail review for substantial changes and a
  repository-wide audit only when requested.
- **ECC:** when enabled, use planning for complex or cross-context changes
  and its Elixir or generic review and testing help only for concrete gaps in
  the project-native review. Prefer the project workflows
  and avoid unrelated language specialists.
  Minimal hooks are recommended; keep the project's guardrails active.
- **Caveman:** when installed, enabled and callable by the model, activate
  it for routine development communication unless the developer opts out.
  Respect the selected mode and requests to stop; do not reactivate it
  after an opt-out. Keep progress updates, implementation reports, errors
  and validation summaries concise without omitting technical details,
  blockers or failed checks. Expand when requested or when architectural
  and security decisions need context. Never compress source code,
  comments, documentation, specifications, commit messages, PR descriptions,
  or user-facing application content. If unavailable, communicate concisely
  without claiming the skill was invoked.
- **Context:** prefer elixir-ls when available, scope exploration to affected
  contexts, delegate independent tasks only when useful, and compact at
  logical milestones while retaining contracts, decisions and pending
  checks. Use fresh sessions for unrelated tasks.
- **Fallback:** if an optional capability is unavailable, use native
  workflows. Never install or enable tools automatically, override user
  preferences or claim an unexecuted review ran.

Scale the workflow to task risk. Small fixes need no separate planner or
specialist. For libraries, workers and CLI projects derived from this
template, follow their actual structure and public contracts rather than
introducing web layers, databases or processes. Project rules and approval
gates take precedence over generic plugin guidance. See MANUAL.md, section 9.
