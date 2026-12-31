# Project bootstrap checklist

Items marked **[decision]** require confirmation from the person responsible.
Skip sections that do not apply to the project.

## 1. Architectural decisions

- [ ] Confirm the domain and purpose; record them in `README.md`.
- [ ] **[decision]** Project type and application name:

  | Project | Command |
  | --- | --- |
  | Service, worker, event processor, agent platform | `make new` |
  | Library | `make new TYPE=lib` |
  | JSON API with Phoenix | `make new TYPE=phoenix ARGS="--no-html --no-assets"` |
  | Web application with LiveView | `make new TYPE=phoenix` |
  | Several applications versioned together | `make new TYPE=umbrella` |
  | Phoenix umbrella | `make new TYPE=phoenix ARGS="--umbrella"` |
  | CLI | `make new TYPE=lib`, then section 3 |

- [ ] **[decision]** Database, if any (`--no-ecto` or `--database` in `ARGS`
      for Phoenix), and where it runs in development.
- [ ] **[decision]** Is there a web interface? It defines Vega's role
      (`AGENTS.md`, "Agent team").
- [ ] **[decision]** One node or a cluster? Distribution changes naming,
      state ownership and network exposure.

## 2. Project

- [ ] Run `make new ...` and `make check`.
- [ ] Sketch the supervision tree: children, order, strategy and what each one
      loses in a crash (`.claude/rules/otp.md`).
- [ ] Name the contexts and their public modules; remove the generated `hello`
      example with its test.

## 3. CLI projects

- [ ] Add `escript: [main_module: MyApp.CLI]` to `project/0` in `mix.exs`.
- [ ] Implement `MyApp.CLI.main/1` with `OptionParser`; build with
      `mix escript.build`. The target machine needs Erlang/OTP installed.
      Use a release when it does not.

## 4. Configuration and secrets

- [ ] Every deployment setting is read and validated in `config/runtime.exs`
      and documented in `README.md`.
- [ ] Development placeholders in `.devcontainer/.env.example`; real values
      only in `.env.local` or the deployment environment.

## 5. Database (when used)

- [ ] Host, user and password for development read from the environment.
- [ ] Release module that runs migrations, and the deploy step that calls it
      (`.claude/docs/database-patterns.md`).

## 6. Web (when used)

- [ ] Authentication approach **[decision]**; authorization per operation.
- [ ] Error mapping in a fallback controller from the first endpoint.
- [ ] Allowed origins, CSRF and session settings reviewed.

## 7. Observability

- [ ] Sensitive fields identified up front; `redact: true` and `Inspect`
      derivations in place.
- [ ] Logger format and metadata; telemetry events for the main operations.

## 8. Production image

- [ ] Umbrella: `releases:` declared in the root `mix.exs`.
- [ ] `make release` works in the container and `make build` on the host.
- [ ] Health check: default (`pid`) or `HEALTHCHECK_URL`.
- [ ] `RELEASE_COOKIE` supplied at run time, or `RELEASE_DISTRIBUTION=none`
      together with `HEALTHCHECK_URL`.

## 9. Quality and documentation

- [ ] CI pipeline that runs `make check` **[decision: provider]**.
- [ ] `README.md` describes the project: architecture, configuration, running
      and testing.
- [ ] `AGENTS.md` "Template status" removed, and its structure section updated
      to the real modules.

## 10. Deploy

- [ ] Registry naming decided (see `.claude/skills/deploy/deploy-config.md`).
- [ ] Orchestrator manifests and automated rollback only on explicit request.

Done when `/validate` passes and the definition of done in `AGENTS.md` holds.
