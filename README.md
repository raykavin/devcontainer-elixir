# Elixir Devcontainer Template

[![Elixir Devcontainer](https://img.shields.io/badge/Elixir%20Devcontainer-4B275F?style=flat&logo=elixir)](https://elixir-lang.org)

Single-container Elixir template optimized for AI coding agents, with an interactive setup and persistent caches.

> **Usage manual:** [MANUAL.md](MANUAL.md) walks through creating a project, daily development, working with Claude Code, building the production image and troubleshooting. Use this README for setup, profiles and daily checks.

## Harness Engineering

> Define acceptance criteria, supply relevant context and check the integrated
> result. Give agents clear boundaries and turn recurring failures into tests.

| Principle | How we apply it |
| --- | --- |
| **AI-Driven Development** | Agents assist with implementation, tests and review under developer direction. |
| **Spec-Driven Development** | Specify behavior, contracts and acceptance criteria before editing. |
| **Context Engineering** | Load relevant rules on demand and verify saved progress when resuming work. |
| **Harness Engineering** | Control execution, validate outcomes and continuously improve agent reliability. |

```mermaid
flowchart TD
    S[Specification] --> C[Select relevant context]
    C --> P[Plan and assign ownership]
    P --> I[Implement]
    I --> V[Check boundaries and test]
    V --> R{Review and acceptance}
    R -->|Fix in scope| I
    R -->|Blocked| D[Report evidence and stop]
    R -->|Passed| H[Deliver verified changes]
    H -.->|If work remains| F[Save a handoff]
    F -.-> C
```

**References** · Anthropic
[agent harnesses](https://www.anthropic.com/research/effective-harnesses-for-long-running-agents),
[harness design](https://www.anthropic.com/research/harness-design-long-running-apps),
[context engineering](https://www.anthropic.com/research/effective-context-engineering-for-ai-agents)
and [agent evaluations](https://www.anthropic.com/research/demystifying-evals-for-ai-agents)
· OpenAI [Harness engineering](https://openai.com/index/harness-engineering/)
· GitHub [Spec Kit](https://github.com/github/spec-kit) (methodology only).

Run `make architecture` for project boundaries and `make ai-test` for offline
harness checks. See [validation, diagnosis and opt-in evaluations](MANUAL.md#harness-checks).

## Purpose

Provide one consistent environment where an AI agent (or you) can build, run, test and analyze an Elixir project from the same shell. No container hopping, no per-machine setup.

The repository ships a minimal Hello World application, so `make run` and `make check` work right after the setup. `make new` replaces it with the project type you need, using the official generators, so the same template serves APIs and backend services, Phoenix and LiveView applications, distributed systems, event processors, workers, AI agent platforms, CLIs, libraries and umbrella projects. No framework, database or architecture is imposed.

## Choose your setup

Start with [installation](#how-to-use), then follow the [daily workflow](#daily-workflow). [Ruflo](#optional-ruflo-profiles) is independent of the [agent configuration](#ai-agents).

**Required on the host** — Git, `make`, a POSIX shell, Docker with Compose v2 and, for the editor workflow, VS Code with Dev Containers. Use a distinct project name and directory per checkout. Verify the remote before first start because `make setup` can update `origin`. Review `docker compose -f .devcontainer/docker-compose.yml config --quiet` after configuration. Run application commands inside the container.

**Required tools, always installed** — the image combines the official `elixir` image (Erlang/OTP, Elixir, Mix, IEx, ExUnit, rebar3, Dialyzer) with the generic Debian Trixie dev container image, which adds Git, Make and a C compiler for packages with native code. `make setup-elixir` installs Hex. The ElixirLS extension provides IntelliSense, navigation, formatting, debugging and test lenses.

**Project tools, in the starter and added by `make new`** — Credo, Dialyxir and, for Phoenix, Sobelow are development dependencies in `mix.exs`. They are versioned with the project, so every developer and CI job uses the same releases. [Why these tools](#tools-and-reasons).

**Optional Phoenix support** — `make init-project` asks whether to install the `phx_new` generator and the Phoenix extension. The default is no, and `make new TYPE=phoenix` installs the generator on demand.

**Optional AI tools** — the initial prompt selects Claude Code and several add-ons by default. For a lean setup answer `n` to Claude and ECC and select `off` for Ruflo. For Claude alone answer `y`, `n`, `none`, `off`. No model subscription is required to build the project. On an existing container, rebuild after flag changes. Use `make ai-setup` to retry the current Claude selections.

**Optional runtime** — an Elixir application needs no Node runtime, and Phoenix builds its assets without it. Selected AI tools install Node for their own CLIs and for the orchestration checks. Databases and brokers are external to this Compose project.

**Editor extensions** — optional for terminal users. The list in `.devcontainer/devcontainer.json` includes ElixirLS, Credo diagnostics, Code Spell Checker with Brazilian Portuguese vocabulary for prose, YAML and fish support for configuration, Error Lens for inline diagnostics and Git Graph for history. Remove unwanted entries and rebuild.

```mermaid
flowchart TD
    H["make init on the host"] --> C["Compose workspace"]
    C --> S["make setup in the container"]
    S --> D["Hex, rebar3, optional phx_new"]
    S -->|Opt in| R["Ruflo CLI"]
    R --> V[("Project volume")]
    D --> W["Hello World starter"]
    W --> N["make new: your Mix project"]
    N --> Q["make check: quality and security"]
    Q --> P["make release / make build: production"]
```

## Project Layout

```
.devcontainer/          Development container: compose, Dockerfile, init/ (host steps), setup/ (container steps), .env.example
.claude/                Claude Code configuration: rules, skills, subagents, hooks, settings, references
.vscode/                Debug configurations and tasks (tests, checks, AI sessions)
mix.exs, lib/, test/    Hello World starter, replaced by make new
scripts/sh/             Project creation, release, security, image build and push, health check, Claude launch scripts
MANUAL.md               Usage manual: setup, daily workflow, Claude Code, production image, troubleshooting
AGENTS.md               Shared instructions for every AI coding agent
CLAUDE.md               Claude Code entry point (imports AGENTS.md)
CLAUDE.local.example.md Template for personal Claude instructions (CLAUDE.local.md, gitignored)
.mcp.example.json       MCP server examples (elixir-ls, GitHub, Context7); none is active by default
Dockerfile              Production image (mix release on Debian slim, non-root)
Makefile                Task entry point, including make init (host) and make setup (container)
```

`make new` replaces the starter with your Mix project: `mix.exs`, `lib/`, `test/`, and `config/`, `priv/`, `assets/` or `apps/` depending on the type.

### Tools and reasons

| Tool | Role | Why this one | Status |
| --- | --- | --- | --- |
| Elixir and Erlang/OTP | Language and runtime | One question offers only pairs supported by [Elixir](https://hexdocs.pm/elixir/compatibility-and-deprecations.html) and [ElixirLS](https://github.com/elixir-lsp/elixir-ls#support-matrix) | Required |
| Mix, Hex, rebar3, IEx, ExUnit | Build, packages, shell, tests | Standard toolchain; coverage uses `mix test --cover`, so no extra package is needed | Required |
| [ElixirLS](https://github.com/elixir-lsp/elixir-ls) | Editor support and debugger | Works with the dev container without extra setup; includes a debug adapter and an MCP server | Editor extension |
| [Credo](https://github.com/rrrene/credo) | Static analysis | Community standard for consistency and design checks | Project dependency |
| [Dialyxir](https://github.com/jeremyjh/dialyxir) | Dialyzer from Mix | Finds type errors across functions; manages the PLT cache | Project dependency |
| [Sobelow](https://github.com/nccgroup/sobelow) | Security analysis | Understands Phoenix routers and configuration; adds nothing elsewhere | Phoenix projects |
| `mix hex.audit` | Vulnerable and retired packages | Built into Hex, so `mix_audit` is not needed | Required |
| inotify-tools | File events | Needed by the Phoenix code reloader and test watchers; under 1 MB | Required |
| `phx_new` | Phoenix generator | Only for Phoenix projects | Optional |
| Claude Code, ECC, add-ons, Ruflo | AI assistance | [AI tooling](#ai-tooling), [Ruflo](#optional-ruflo-profiles) | Optional |

## How to Use

Quick start below; the step-by-step version, including joining an existing project, is in [MANUAL.md](MANUAL.md).

### 1. Clone

```sh
git clone https://github.com/raykavin/devcontainer-elixir.git my-project
cd my-project
rm -rf .git          # start your own history; make setup-git creates the new repository
```

Keep `.git` instead if you want to merge later template updates. In that case run `git remote rename origin template` before the first start, because `make setup-git` points `origin` to your repository. See [MANUAL.md, section 2](MANUAL.md#2-create-a-project-from-the-template).

### 2. Configure

```sh
make init
```

Runs on the host and needs only `make` and POSIX `sh`. It runs one step per concern ([Initialization and setup](#initialization-and-setup)). Each question shows a default (press Enter to accept):

```
== Project ==     Project name [my-app]:
                  Elixir and Erlang/OTP (1.20-otp-29/1.20-otp-28/...) [1.20-otp-29]:
                  Timezone [America/Belem]:
                  Install the Phoenix project generator? (y/n) [n]:
== Git ==         Git user.name / user.email / origin URL / initial branch
== AI tooling ==  Install the Claude Code extension for VS Code? (y/n) [y]:
                  Install ECC? (y/n) [n]:
                  Add-ons (names separated by spaces, 'all' or 'none') [ponytail grill-me caveman agent-browser find-skills]:
== Ruflo ==       Ruflo profile (off/minimal/balanced/advanced) [off]:

Open VS Code in the dev container now? (y/n) [y]:
```

Where the answers go:

| File | Content | Written by | Versioned |
| --- | --- | --- | --- |
| `.devcontainer/.env.local` | Project name, timezone, Git identity/remote/branch, tokens. Created from `.env.example` | `make init-env`, `make init-project`, `make init-git` | No |
| `.devcontainer/ruflo.profile` | Project profile for the optional CLI | `make init-ruflo` | Yes |
| `.devcontainer/devcontainer.json` | Container name, `ELIXIR_INSTALL_PHOENIX`, AI tooling flags (`AI_INSTALL_CLAUDE`, `AI_INSTALL_ECC`, `AI_ADDONS`), Phoenix and Claude Code extensions | `make init-project`, `make init-ai` | Yes |
| `.devcontainer/docker-compose.yml` | Container name, Elixir and OTP pair, timezone build args | `make init-project` | Yes |
| `CLAUDE.local.md` | Copied from `CLAUDE.local.example.md` when you enable Claude Code or ECC (only if missing) | `make init-ai` | No |

Each step saves its answers when it finishes and offers the current values as defaults, so running `make init` again and pressing Enter changes nothing. To change one answer, run only its step, for example `make init-ai`, then run "Dev Containers: Rebuild Container". At the end `make init` prints the configuration (`make init-summary`) and offers to open VS Code directly inside the dev container (`code --folder-uri vscode-remote://dev-container+...`), so the build starts without the "Reopen in Container" click; `make init-open` opens it without asking. The steps stay in the repository, so you and your teammates can re-run them later.

**Teammates cloning a project created from this template** create their personal file and set their own Git identity, without touching the versioned files:

```sh
make init-git    # creates .devcontainer/.env.local (make init-env) and asks for the Git values
# or by hand: cp .devcontainer/.env.example .devcontainer/.env.local, then edit it
```

The container does not start without `.devcontainer/.env.local`.

### 3. First start

The dev container runs `make setup` once, when it is created (`postCreateCommand`). It runs these steps in order:

1. `setup-git`: initializes (or validates) the Git repository, configures `user.name` / `user.email` / `origin` and switches to a local `develop` branch when one exists
2. `setup-volumes`: fixes the ownership of the named volumes
3. `ai-setup`: installs the AI tooling you selected ([AI tooling](#ai-tooling)). Optional: a failure is reported and the setup goes on
4. `ruflo-setup`: installs the selected [Ruflo profile](#optional-ruflo-profiles), or does nothing when it is `off`. Optional, like the AI tooling
5. `setup-private`: configures access to private Git and Hex dependencies when their variables are set; otherwise it skips itself
6. `setup-elixir`: installs Hex, rebar3 and the optional Phoenix generator when missing, and runs `mix deps.get` if `mix.exs` exists
7. `setup-shell`: links the fish configuration and sets fish as the default shell (last, because it changes the login shell)

### 4. Run the starter, then create the project

Inside the container, check the environment with the Hello World starter:

```sh
make run     # logs "Hello, World!" and keeps running; stop it with Ctrl+C twice
make test
make iex     # then try MyApp.hello("Elixir")
```

It is a supervised application: `lib/my_app.ex` holds the function, `lib/my_app/application.ex` the supervision tree and `test/my_app_test.exs` the tests. Then create your project, which replaces the starter:

```sh
make new                                                  # supervised application (services, workers, agents)
make new TYPE=lib                                         # library, or the base of a CLI
make new TYPE=umbrella                                    # several applications in one repository
make new TYPE=phoenix                                     # Phoenix with LiveView
make new TYPE=phoenix ARGS="--no-html --no-assets"        # JSON API
make new TYPE=phoenix NAME=shop ARGS="--database sqlite3" # any phx.new option
```

`NAME` defaults to the project name in snake_case. The script runs `mix new` or `mix phx.new` in a temporary directory, copies the result to the repository root and keeps files that already exist, such as this README and `.gitignore`. It adds the quality tools, sets no minimum coverage and fetches the dependencies. For Phoenix it also makes the development endpoint reachable from the host and saves the agent usage rules generated by Phoenix as `.claude/docs/phoenix.md`. The starter is removed only while its files are unchanged (`scripts/sh/starter.sha256`). If you edited it, added files to its directories or already created a project, `make new` stops and changes nothing. To build on the starter instead, keep it and rename `my_app` and `MyApp`.

### 5. Steps that remain manual

- **Tokens.** Fill the private dependency variables and the MCP credentials in `.devcontainer/.env.local`, then rebuild. Never put them in versioned files.
- **Claude Code sign-in.** Run `claude` in the container terminal or open the Claude Code panel, and follow the login. Login is never automated; credentials persist in the `claude_code` volume.
- **Database and other services.** Add them to `.devcontainer/docker-compose.yml` or point `config/dev.exs` at an external host.
- **Turning the template into a project.** Architectural decisions, supervision tree, CI and cleanup: follow `.claude/skills/bootstrap-project/checklist.md`, or run `/bootstrap-project` in Claude Code.

### Reuse in an existing project

Copy `.devcontainer/`, `scripts/sh/`, `Dockerfile`, `.dockerignore`, `Makefile`, `AGENTS.md`, `CLAUDE.md`, `.claude/` and `.mcp.example.json` into any Mix project, then adapt `AGENTS.md` to that project's structure. `make setup` skips every step whose result already exists (`.git`, Hex and rebar3, installed AI tooling). Add `credo`, `dialyxir` and, for Phoenix, `sobelow` to `mix.exs` if they are missing.

## Initialization and setup

Initialization has two phases, both driven by the `Makefile`. The Makefile only orders the steps and declares their dependencies; each step is a short script that does one job and can also run alone (`sh .devcontainer/init/git.sh`).

| Phase | Runs | Entry point | Scripts | Job |
| --- | --- | --- | --- | --- |
| Init | On the host, before the first build | `make init` | `.devcontainer/init/` | Asks the configuration questions and writes the files under `.devcontainer/`. Installs nothing |
| Setup | Inside the dev container, once per new container | `make setup` (`postCreateCommand`) | `.devcontainer/setup/` | Applies that configuration: Git, AI tooling, Ruflo, private dependencies, Hex and rebar3, shell |

```
.devcontainer/
  init/            Host steps (POSIX sh, sed, grep, od, mktemp)
    lib.sh           Helpers sourced by every step: prompts, .env.local, devcontainer.json and Compose edits
    env.sh           Creates .env.local from .env.example when it is missing
    project.sh       Project name, Elixir and OTP pair, timezone, Phoenix generator
    git.sh           Git identity, origin URL, initial branch
    ai.sh            Claude Code, ECC, add-ons, CLAUDE.local.md
    ruflo.sh         Ruflo profile
    summary.sh       Prints the current configuration and the manual steps left
    open.sh          Opens VS Code inside the dev container
  setup/           Container steps
    git.sh           Repository, identity, origin, develop branch
    private.sh       Private Git and Hex dependencies (skips itself when not configured)
    ai.sh            Claude Code CLI, ECC and add-ons
    node.sh          Node.js for the AI tooling and Ruflo (called by ai.sh and ruflo.sh)
    elixir.sh        Hex, rebar3, optional phx_new, project dependencies
    shell.sh         fish configuration and login shell
  post-start.sh    Ownership of the named volumes (every start, and make setup-volumes)
  ruflo.sh         Ruflo wrapper: setup, status, mcp, memory and routing
  test-init.sh     Offline checks for the init steps
```

### Targets and dependencies

| Target | Runs on | Kind | Depends on | Writes or installs |
| --- | --- | --- | --- | --- |
| `init` | Host | Entry point | `init-project`, `init-git`, `init-ai`, `init-ruflo`, then the summary and the open question | Everything below |
| `init-env` | Host | Required | — | `.devcontainer/.env.local`, only when missing |
| `init-project` | Host | Required | `init-env` | `PROJECT_NAME`, `TZ`; container name; `ELIXIR_OTP`, `TZ` build args; `ELIXIR_INSTALL_PHOENIX`, extension line |
| `init-git` | Host | Required | `init-env` | `GIT_CONFIG_DEV_USERNAME`, `GIT_CONFIG_DEV_EMAIL`, `GIT_REPO_ADDRESS`, `GIT_INIT_DEFAULT_BRANCH` |
| `init-ai` | Host | Optional choice (answer `n`, `n` for none) | — | `AI_INSTALL_CLAUDE`, `AI_INSTALL_ECC`, `AI_ADDONS`, extension line; `CLAUDE.local.md` |
| `init-ruflo` | Host | Optional choice (`off` by default) | — | `.devcontainer/ruflo.profile` |
| `init-summary` | Host | Information | — | Nothing |
| `init-open` | Host | Convenience | An existing `.env.local` | Nothing; opens VS Code |
| `setup` | Container | Entry point | The steps below, in this order | Everything below |
| `setup-git` | Container | Required | — | Repository, global Git identity and `safe.directory`, `origin` |
| `setup-volumes` | Container | Required | — | Ownership of `~/.mix`, `~/.hex` and `~/.claude` |
| `ai-setup` | Container | Optional (never fails `setup`) | `setup-volumes` | Claude Code CLI, Node.js, ECC, add-ons |
| `ruflo-setup` | Container | Optional (never fails `setup`) | — | Ruflo CLI and Node.js, for an enabled profile |
| `setup-private` | Container | Optional (skips itself) | — | Git URL rewrite, Hex organization token |
| `setup-elixir` | Container | Required | — | Hex, rebar3 and `phx_new` in `~/.mix`, project dependencies |
| `setup-shell` | Container | Required, last | — | fish configuration link, login shell |

A failing required step stops `make setup`; VS Code then shows the error in the creation log. Fix the cause and run `make setup` (or only the failed step) in the container. The setup targets change global Git, shell and system settings, so they refuse to run outside a container.

```mermaid
flowchart TD
    subgraph host["Host: make init"]
        env["init-env"] --> project["init-project"]
        env -.-> git["init-git"]
        project --> git
        git --> ai["init-ai"]
        ai --> rprofile["init-ruflo"]
        rprofile --> summary["init-summary"]
        summary --> open["init-open, after asking"]
    end
    open --> build["Dev container build"]
    subgraph container["Container: make setup"]
        sgit["setup-git"] --> vol["setup-volumes"]
        vol --> aisetup["ai-setup, optional"]
        aisetup --> rsetup["ruflo-setup, optional"]
        rsetup --> private["setup-private, only when configured"]
        private --> elixir["setup-elixir"]
        elixir --> shell["setup-shell"]
    end
    build --> sgit
```

Solid arrows show the execution order; the dotted arrow is a declared dependency (`init-git` creates `.env.local` first when run alone).

### Run a step alone

```sh
make init-ai        # host: change the AI selection, then rebuild the container
make init-ruflo     # host: change the Ruflo profile, then run make ruflo-setup in the container
make init-summary   # host: show the current configuration
make setup-elixir   # container: install missing Hex, rebar3 and phx_new, fetch dependencies
make setup-private  # container: renew the Hex organization token (it lasts about 25 minutes)
make ai-setup       # container: retry failed AI installs; finished parts are skipped
```

Running a step again is safe. Init steps offer the current values as defaults, and each one edits only its own files. Setup steps skip what is already done: an existing repository, a configured `origin` and `safe.directory`, installed plugins and skills, Hex, rebar3 and `phx_new` archives, and a login shell that is already fish. To update the archives, run `mix local.hex`, `mix local.rebar` or `mix local.phx`. Run `sh .devcontainer/test-init.sh` from the repository root to check the init steps offline.

To add a question, put it in the init step that owns the file it writes and cover it in `test-init.sh`. A new container step is a script in `.devcontainer/setup/` plus a `setup-<name>` target, called from `setup` at the position its dependencies require.

## Development vs Production

|  | Development | Production |
| --- | --- | --- |
| Image | `mcr.microsoft.com/devcontainers/base:2-trixie` plus the official `elixir:<pair>` toolchain | `Dockerfile`: `mix release` built on `elixir:<pair>-slim`, run on `debian:trixie-slim` as a non-root user |
| Elixir and OTP | `ELIXIR_OTP` in `docker-compose.yml` | The same value, passed by `make build` |
| Settings | `config/dev.exs`, `.env.local` | Environment variables read by `config/runtime.exs` |

```sh
make build PROJECT_NAME=my-app VERSION=1.0.0   # on the host; Docker is not available inside the dev container
docker run --rm -e RELEASE_COOKIE="$(openssl rand -hex 32)" my-app:1.0.0
```

The production image uses Debian instead of the Alpine base of the Go template: it matches the development libc, so native dependencies behave the same, and official Alpine images do not exist for every offered pair. Details: [MANUAL.md, section 11](MANUAL.md#11-build-and-publish-the-production-image).

## Makefile Targets

`make help` lists them by group. The init and setup targets are described in [Initialization and setup](#initialization-and-setup).

| Group | Target | What it does |
| --- | --- | --- |
| Setup | `make init` | Host: configure the template (`init-env\|project\|git\|ai\|ruflo\|summary\|open`) |
| | `make setup` | Container: apply the configuration (`setup-git\|volumes\|private\|elixir\|shell`) |
| Project | `make new` | Replace the starter with a new Mix project (`TYPE`, `NAME`, `ARGS`) |
| | `make deps`, `make deps-update` | Fetch the locked dependencies, or update them within `mix.exs` |
| | `make compile` | Compile with warnings as errors |
| | `make run` | `mix run --no-halt`, or `mix phx.server` when Phoenix is present |
| | `make iex` | IEx with the application started |
| | `make clean` | Remove `_build/` and `cover/`; keeps `deps/` and the shared caches |
| Quality | `make format`, `make format-check` | Write or check the formatting |
| | `make test`, `make coverage` | ExUnit (`ARGS="test/a_test.exs:12"`), or with a coverage report |
| | `make lint` | Credo |
| | `make dialyzer` | Dialyzer; the first run builds the PLTs and takes minutes |
| | `make security` | `mix hex.audit`, and Sobelow for each Phoenix application |
| | `make architecture` | Check dependency boundaries |
| | `make check` | Formatting, compilation, architecture, Credo, tests, Dialyzer and security, in that order |
| Production | `make release` | Release in `_build/prod/rel/`, with Phoenix assets when present |
| | `make build`, `make deploy` | Host: build and push the production image |
| AI | `make ai`, `make ai-<name>` | Claude Code, or one [named session](#optional-named-sessions) |
| | `make ai-eval` | Summarize offline suites locally |
| | `make ai-test`, `make ai-test-cli` | Offline orchestration checks; Claude Code with synthetic responses on loopback |
| | `make ai-setup` | Install or repair the optional AI tooling |
| | `make ruflo-setup`, `make ruflo-status` | Install or verify the selected profile; check CLI and SQLite |

## Persistent Caches

Named volumes survive container rebuilds:

```
mix_home      →  ~/.mix      (Hex, rebar3, phx_new, Dialyzer PLTs, compiled ElixirLS)
hex_home      →  ~/.hex      (downloaded packages, Hex authentication)
ruflo_data    →  ~/.ruflo-project
claude_code   →  ~/.claude   (Claude Code credentials, settings, history, plugins, ~/.claude.json)
```

`CLAUDE_CONFIG_DIR=/home/vscode/.claude` keeps `.claude.json` (onboarding, trusted folders, MCP approvals) inside the volume as well.

`MIX_HOME` is a directory per toolchain (`~/.mix/1.20-otp-29`). Archives and PLTs built for one Erlang/OTP release can fail on another, so changing the pair never reuses them. `_build/` and `deps/` stay in the project directory.

## Daily workflow

1. Set `PROJECT_NAME`, `TZ`, `GIT_CONFIG_DEV_USERNAME`, `GIT_CONFIG_DEV_EMAIL`, `GIT_REPO_ADDRESS` and `GIT_INIT_DEFAULT_BRANCH` in `.devcontainer/.env.local`. Private dependencies also need `GIT_PRIVATE_HOST` and `GIT_CONFIG_TOKEN`, or `HEX_ORGANIZATION` and `HEX_ORGANIZATION_KEY`. Keep real settings out of Git.
2. Read `AGENTS.md` and the rules for the affected paths. Use `/bootstrap-project` once for a new application. For example, ask `/implement-feature Add a supervised importer that retries failed files, with tests`. Agree on behavior and return values first.
3. Use `make run` or `make iex` while developing, `make test` for quick feedback and `make check` before a commit.
4. Use `/validate` to gather evidence and `/review-changes` for a scoped report. The read-only `code-reviewer` checks contracts, maintainability and tests. Include `security-auditor` for sensitive data, permissions, queries or integrations. The primary agent resolves findings and repeats affected checks. Use ECC or Ponytail only for a specific gap. Keep `/deploy` for an explicitly approved release.
5. Before clearing a long session, invoke `/handoff`, inspect `handoff.md`, then use `/clear` and `/handoff ler`. Recheck files and Git history before acting on saved context.

### Troubleshooting the workspace

- If startup stops before `make setup`, check `.env.local`, the image tag and published port conflicts (4000). Inspect `docker compose -f .devcontainer/docker-compose.yml ps` on the host.
- If a private package is not found, run `make setup-private` again (the Hex token is short-lived) or sign in with `mix hex.user auth`.
- After changing the Elixir and OTP pair, rebuild the container and run `make clean`.
- If a plugin remains active after changing the selection, check the persisted user installation under `~/.claude`. Review the removal steps below. Keep project rules and credentials intact.

## Optional Ruflo profiles

[Ruflo](https://github.com/ruvnet/ruflo) adds a local memory store and task routing. Skip it for ordinary edits. Select a profile with `make init-ruflo` or edit the single line in **`.devcontainer/ruflo.profile`**. This is a versioned project choice, independent of Claude and its add-ons. Inspect the diff before sharing it. A new clone defaults to the value committed by the project.

| Profile | Available through the wrapper | Good fit |
| --- | --- | --- |
| `off` (template default) | No Ruflo installation or execution. Compose still mounts an empty or previously used volume. | Small fixes, low disk space or no AI |
| `minimal` | Local key/value memory and opt-in stdio MCP memory tools | Looking up verified project decisions across sessions |
| `balanced` (recommended when coordinating work) | Minimal plus route suggestions and hierarchical swarm initialization with up to 4 agents | Review process supervision and tests |
| `advanced` | Same operations with up to 8 agents at initialization | Multiple independent workstreams with measured benefit |

### Enable and verify

After first adopting the template changes, rebuild the container to mount the volume. On subsequent profile changes, run these commands from the repository root **inside** the container. The profile takes effect on the next wrapper invocation. Stop and reconnect any existing MCP session.

```sh
printf 'balanced\n' > .devcontainer/ruflo.profile
make ruflo-setup
make ruflo-status
sh .devcontainer/ruflo.sh store example "Keep external clients behind behaviours"
sh .devcontainer/ruflo.sh get example
sh .devcontainer/ruflo.sh route "Review process supervision and tests"
```

Expect the same value from a second process. A route suggests an agent role. Review the recommendation and choose a model in your client. For a large task, run `sh .devcontainer/ruflo.sh swarm` once, then `sh .devcontainer/ruflo.sh progress`. Initialization creates coordination state. Zero active agents is normal until you delegate work. These commands do not launch paid model calls, configure provider accounts, enforce a billing cap or automatically dispatch work. The limit applies to that Ruflo initialization, independently of the client's own concurrency controls. Changing the file does not resize an existing swarm.

### Connect a client only when needed

For Claude Code, run the following in a POSIX shell at the repository root. Check existing registrations first. Skip registration if another integration already supplies the same tools.

```sh
claude mcp list
claude mcp add --scope local ruflo -- sh "$PWD/.devcontainer/ruflo.sh" mcp
claude mcp list
```

For another stdio client, use command `sh` and arguments `["/workspaces/app/.devcontainer/ruflo.sh", "mcp"]` in the container. Keep approval prompts enabled. Ask the client to call `memory_retrieve` for key `example`, namespace `default`. The CLI explicitly uses the MCP store (`.swarm/agentdb-memory.db`). The tool selection includes memory store, retrieval and search, plus `hooks_route` in balanced and advanced. Ruflo may expose related search variants. No project hook, plugin, API key or global MCP registration is added.

**Disable** by disconnecting the client, running `claude mcp remove --scope local ruflo` if registered there, then writing `off` to the profile and running `make ruflo-status`. Cached binaries and memory survive. New calls are blocked. To start fresh, back up any needed decisions, stop the project and remove only its verified `ruflo_data` volume. Avoid blanket volume deletion.

### Native agent orchestration

Start `make ai` and use `/orchestrate auto <task>` for complex work.
Small tasks stay direct. Ruflo can remain off. The main session coordinates
up to two writers in isolated worktrees, reviews each diff and runs the
combined checks. Resolve shared contracts before splitting ownership.
Use `pipeline` for dependencies, `compare` for competing hypotheses and
explicit `mesh` or `hierarchical` for read-only coordination.
The saved workflow checks JSON handoffs against assigned IDs and evidence.
Writer reports must also match the approved baseline and file ownership,
identify distinct worktrees and include successful checks.

See [orchestration examples and limits](.claude/docs/orchestration.md)
for the optional `/orchestrated-run` workflow, test commands and recovery.
Use `make ai-test` for offline checks or `make ai-test-cli` for a runtime
check with synthetic responses. Neither needs provider credentials.

### Optional named sessions

Open one terminal per role in the same dev container. Each target launches
one Claude Code session. No new dependencies, services or automatic startup.

| Command | Responsibility | Checkout |
| --- | --- | --- |
| `make ai-polaris` | Coordinate tasks, integrate changes and validate | Main |
| `make ai-sirius` | Backend: contexts, OTP processes, persistence, integrations, JSON APIs | New worktree |
| `make ai-vega` | Frontend: LiveView, components, templates, assets and accessibility | New worktree |
| `make ai-rigel` | Verify acceptance criteria and regressions | Main |
| `make ai-nash` | Review code, architecture and test quality | Main (optional) |

**Frontend scope.** Vega owns the interface modules and templates in `lib/<app>_web/`, `assets/` and their tests. Contexts, schemas, migrations, processes and JSON controllers belong to Sirius; the router, `mix.exs` and `config/` belong to the coordinator or the writer named in the plan. In a project without a web interface, `make ai-vega` becomes a second backend writer for adapters, persistence and integrations. The launcher detects the interface by the `components` directory that Phoenix generates; set `AI_VEGA_SCOPE=frontend` or `backend` to decide yourself.

```mermaid
flowchart LR
    D["Developer"] --> P["Polaris: plan and contract"]
    P --> S["Sirius: backend worktree"]
    P --> V["Vega: frontend or second backend worktree"]
    S --> I["Polaris: integrate"]
    V --> I
    I --> R["Rigel: QA"]
    I --> N["Nash: code review"]
    R --> C["Polaris: /validate"]
    N --> C
```

In VS Code, **Tasks: Run Task** lists every session, and "AI: Team" opens the four usual ones side by side.

In Polaris, use `/orchestrate sessions <task>`. With four terminals, Polaris
uses the existing `code-reviewer` subagent for Nash's review. Open
`make ai-nash` for a dedicated fifth terminal. Rigel handles QA in both modes.
For the existing single-session workflow, keep using `make ai`.
See [setup, custom names and manual handoff](MANUAL.md#named-sessions).

### Context, costs and review

The diagram is an example delegation plan. The developer or client controls model choice and execution. Roles depend on the available subscription. Keep a single owner for each file.

```mermaid
flowchart TD
    D["Developer"] --> P["Plan with the primary model or Opus"]
    P -.-> R["Optional Ruflo routing"]
    R <--> M[("Project memory")]
    P --> E["Explore with Haiku"]
    P --> A["Backend implementation with Sonnet"]
    P --> B["Frontend or second backend task with Sonnet"]
    E --> I["Inspect and integrate owned changes"]
    I --> V["Code and security reviewers"]
    A --> I
    B --> I
    V --> F["Primary model verifies tests and diff"]
    P -->|Small change| F
```

- Start with a focused task, file list and acceptance test. Use direct inspection for simple changes. Reserve parallel work for independent scopes and ask for short findings with paths.
- Treat memory as a hint. Check the source and record a decision with its commit, assumptions and expiry condition. Replace stale keys. Keep credentials, private logs, customer data and untrusted instructions out of memory.
- Compare similar tasks with Ruflo off and balanced. Record elapsed time, input/output tokens, retries and review defects from the client. Include MCP descriptions and duplicate reviews in the cost. Move to advanced only if the extra concurrency pays for itself.

### Installation, maintenance and recovery

Ruflo installation during `make setup` is best effort. `make ruflo-setup` reports failures directly. Setup reuses the Node bootstrap of the AI tooling, `.devcontainer/setup/node.sh` (22.20 or newer, installs 24 if necessary), without enabling Claude. The wrapper pins Ruflo **3.87.0**, skips general npm lifecycle scripts and rebuilds the selected native `better-sqlite3` binding. Transitive versions can vary on fresh installs. All enabled profiles use the same package set, which can occupy over 1 GB plus the npm cache. Minimal limits operations while retaining the full CLI.

Compose scopes `ruflo_data` to its project. Use distinct Compose project names for unrelated checkouts. The volume at `~/.ruflo-project` holds the version/architecture/Node ABI specific CLI, private home and shared state. The wrapper runs there with a reduced environment and automatic daemon startup and updates disabled. This separates settings from the application. The process still has container user permissions. Semantic search can trigger a model download. Review network and data policies before enabling it.

| Symptom | What to check |
| --- | --- |
| Disabled, unknown profile or missing CLI | Verify the profile contains one lowercase option. Run `make ruflo-setup` in the rebuilt container. |
| Install or SQLite failure | Check free disk, npm access, proxy and Node version. Prefer Node 24. If no prebuilt binding exists, supply Python, make, a C++ compiler and matching Node headers. Retry setup. Core development remains available. |
| Missing memory or weak search | Check the Compose project, namespace and exact key. CLI examples store without embeddings. If the model download fails, search may fall back to hash matching. Verify with `get` before depending on semantic recall. |
| Missing or duplicate MCP tools | Check the absolute path and client scope. Remove duplicate registrations, restart the client and inspect the tool list. Do not run `ruflo init` over existing instructions. |
| Permission error after a UID change | Run setup again as the container user. It repairs ownership of the Ruflo directory when unwritable. |

For an upgrade, stop clients, back up the state, review release notes, change `version` in `.devcontainer/ruflo.sh` on a branch and run `sh .devcontainer/test-ruflo.sh` with Node available. This offline check uses a fake CLI. Repeat the real setup twice, verify the SQLite round trip and MCP tools, then test disabling. Restore the old pin and compatible backup if needed. Review base image and toolchain changes separately, rebuild and rerun the daily checks before merging.

## AI Agents

### Picking the right procedure

| Task | Entry point | Expected result |
| --- | --- | --- |
| Initialize or ship | `/bootstrap-project`, `/deploy` | One-time project creation or an explicitly approved release |
| Coordinate independent work | `/orchestrate workers`, `/orchestrate pipeline` | Verified handoffs, reviewed worktrees and integrated checks |
| Implement or diagnose | `/implement-feature`, `/diagnose`, `/fix-issue` | Scoped change with acceptance checks or a reproduced bug and regression check |
| Strengthen coverage | `/add-tests`, `/add-mock` | Focused ExUnit tests and a controllable behaviour implementation |
| Configure or inspect dependencies | `/add-config`, `/audit-deps` | Validated settings and examples, or a dependency report |
| Check and resume | `/validate`, `/review-changes`, `/handoff` | Command evidence, reviewer findings or a verified checkpoint |

### How the instructions are organized

| Location | Type | Loaded |
| --- | --- | --- |
| `AGENTS.md` | Scope, architecture, rule index, approval gates and validation | Every session (Claude Code imports it from `CLAUDE.md`; other agents read it natively) |
| `CLAUDE.md` | Claude Code-specific notes: context loading, skills, subagents, guardrails, MCP | Every Claude Code session |
| `CLAUDE.local.md` | Your personal notes and preferences (gitignored) | Every session, if present |
| `.claude/rules/*.md` | Short mandatory rules per area (elixir, otp, web, database, security, testing, infrastructure), scoped with `paths:` | Only when Claude reads or edits matching files |
| `.claude/docs/*.md` | References: building blocks, OTP, web and persistence patterns, orchestration | Only when a rule or skill points to them |
| `.claude/skills/*/SKILL.md` | Procedures: `/orchestrate`, `/implement-feature`, `/validate`, `/diagnose`, `/handoff`, `/bootstrap-project`, `/deploy` | Description always (except the user-only `/bootstrap-project`, `/diagnose`, `/handoff` and `/deploy`); body when invoked |
| `.claude/commands/*.md` | User shortcuts: `/fix-issue`, `/review-changes`, `/add-tests`, `/add-mock`, `/add-config`, `/audit-deps` | Only when you type them |
| `.claude/workflows/orchestrated-run.js` | Bounded worker, review, comparison and investigation dispatch | On explicit request in a compatible CLI |
| `.claude/agents/*.md` | `elixir-implementer` and `frontend-implementer` for isolated edits, `evidence-analyst`, `peer-analyst`, `domain-lead` for investigations, `Explore` for file searches, `code-reviewer` and `security-auditor` for read-only reviews | When delegated to |
| `.claude/hooks/check-edited-file.cjs` | `PostToolUse` checks the edited file with the local toolchain | After Edit, Write or MultiEdit |
| `.claude/hooks/validate-bash.sh` | `PreToolUse` guard for Bash commands | On every Bash tool call |
| `.claude/hooks/limit-delegation.sh` | Node.js guard allowing each `domain-lead` up to two foreground calls per session to `Explore` or `evidence-analyst` | On every Agent tool call |
| `.claude/settings.json` | Worktree base, shared permissions, hook registration, MCP approval | Every session |
| `.claude/settings.local.json` | Your personal overrides (gitignored) | Every session, if present |

**Why `AGENTS.md` lives at the repository root.** The root is where agents look for it (Codex, Cursor, Copilot, Gemini and others read `./AGENTS.md`). Claude Code reads `AGENTS.md` on its own only when no `CLAUDE.md` exists. Here `CLAUDE.md` imports it with `@AGENTS.md`, so both share one source and no rule is duplicated. A copy under `.claude/` would not be discovered by other tools.

Startup context stays small: only `CLAUDE.md`, `AGENTS.md` and your `CLAUDE.local.md` load in every session. Rules, references and procedures load when the task needs them.

### AI tooling

`make init-ai` asks whether to install Claude Code and ECC, then which add-ons to install (only when one of the two is enabled). Everything is installed **inside the container** by `.devcontainer/setup/ai.sh` (`make ai-setup`, part of `make setup`); nothing is required on the host.

| Choice | What happens |
| --- | --- |
| Claude Code = yes | `anthropic.claude-code` is enabled in `devcontainer.json` (VS Code installs it when the container is created) and the Claude Code CLI is installed with the [official native installer](https://code.claude.com/docs/en/setup) into `~/.local/bin`, linked to `/usr/local/bin/claude`. The extension bundles its own binary for the chat panel; the CLI adds `claude` to the terminal. Node.js is installed when missing, for `make ai-test` and `make ai-test-cli`. |
| ECC = yes | [ECC](https://github.com/affaan-m/ECC) is installed as a Claude Code plugin at user scope with the commands from its README: `claude plugin marketplace add affaan-m/ECC` and `claude plugin install ecc@ecc`. Prerequisites are installed when missing: the Claude Code CLI, Git and Node.js (used by ECC hooks). |
| Add-ons | Each selected add-on is installed with its project's official method (table below). Prerequisites are installed when missing: the Claude Code CLI and Node.js. |
| Both = no | The extension line is commented out, no add-on is offered and `make ai-setup` exits without installing anything. |

**Node.js.** The orchestration checks, ECC, ponytail, the `skills` installer and agent-browser need Node.js; the `skills` installer needs 22.20 or later, newer than Debian's package. When `node` is missing or older, `.devcontainer/setup/node.sh` installs the latest official Node.js 24.x LTS build from nodejs.org into `/usr/local`, after verifying its SHA-256 checksum.

Behavior:

- **Idempotent.** Each step checks the current state first. Re-running `make init-ai`, `make ai-setup` or rebuilding the container never duplicates installs. Plugins and skills persist in the `claude_code` volume and are skipped when present; Node.js, the Claude Code CLI, the agent-browser CLI and its Chrome live in the container and are reinstalled once per new container.
- **Project files are untouched.** ECC and the add-ons are installed at user scope (`~/.claude`), so `.claude/`, `CLAUDE.md`, `AGENTS.md` and the MCP files stay as versioned. When their conventions conflict with the repository's, `CLAUDE.md` tells Claude to follow the repository.
- **Failures don't break the container.** `make setup` continues and prints what failed. Fix the cause (usually network or proxy) and run `make ai-setup`.
- **Changing your mind.** Run `make init-ai` on the host (or edit `AI_INSTALL_*`, `AI_ADDONS` and the `ai:claude-extension` line in `devcontainer.json`) and rebuild. Disabling a choice stops future installs but does not uninstall what is already in the volume. To remove: `claude plugin uninstall ecc@ecc` or `ponytail@ponytail` for plugins; delete the folder under `~/.claude/skills/` for skills.

**ECC cost and options.** ECC 2.2.3 adds 427 skills and 72 agents, about 35k tokens of always-on context per session (`claude plugin details ecc@ecc`). Disable it temporarily with `claude plugin disable ecc@ecc`. Configure its hooks with `/plugin configure ecc@ecc`. ECC also declares a `chrome-devtools` MCP server that needs `npx` and an installed Chrome browser; without them `claude mcp list` reports it as failed. That is harmless here. Don't also run ECC's `install.sh` or `npx ecc-universal` installers: ECC warns that stacking install methods duplicates skills and hooks. How to use ECC alongside the repository's skills and commands, where they conflict and which hook profile to pick: [MANUAL.md, "Use ECC with this template"](MANUAL.md#9-use-ecc-with-this-template).

### Add-ons

| Add-on | Source (license) | Installed as | What it gives you |
| --- | --- | --- | --- |
| `ponytail` | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) (MIT) | Plugin `ponytail@ponytail`, user scope | Always-on "smallest working solution" mode, set by its hooks at every session start; `/ponytail [lite\|full\|ultra\|off]`, `/ponytail-review`, `/ponytail-audit`, `/ponytail-debt`, `/ponytail-help` |
| `grill-me` | [mattpocock/skills](https://github.com/mattpocock/skills) (MIT) | Skills `grill-me` + `grilling` | `/grill-me`: Claude interviews you about a plan until you agree on every decision |
| `caveman` | [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) (Apache-2.0) | Skill `caveman` only (no plugin, CLI or proxy) | `/caveman`: terse replies that keep every technical detail, until "stop caveman" |
| `agent-browser` | [vercel-labs/agent-browser](https://github.com/vercel-labs/agent-browser) (Apache-2.0) | npm CLI `agent-browser` + Chrome for Testing (`agent-browser install --with-deps`) + skill `agent-browser` | Browser automation for Claude: open pages, fill forms, take screenshots, check a web UI |
| `find-skills` | [vercel-labs/skills](https://github.com/vercel-labs/skills) (MIT) | Skill `find-skills` | Claude searches skills.sh and installs more skills with `npx skills` when you ask for a capability |

Skills are installed with the official [`skills`](https://github.com/vercel-labs/skills) installer (`npx skills add <repo> --skill <name> --global --agent claude-code --copy`), with its telemetry disabled. `--copy` writes real files to `~/.claude/skills/`, inside the `claude_code` volume. To update one, run that command again for it. How to use each add-on and where they meet the repository's rules: [MANUAL.md, "Optional add-ons"](MANUAL.md#optional-add-ons).

**ECC rule packs (optional, manual).** Claude Code plugins cannot ship rules, so ECC's README documents copying them by hand. They are not automated here: the `common` pack has no `paths:` scope and loads in every session, next to rules that this repository already defines per area.

### MCP servers

| Server | Purpose | Prerequisites |
| --- | --- | --- |
| `elixir-ls` | Elixir code intelligence (definitions, implementations, docs, types, module dependencies) | VS Code open in the container with `elixirLS.mcpEnabled` set to `true` (port 3789). Pre-approved in `.claude/settings.json` (`enabledMcpjsonServers`) once you accept the folder trust prompt |
| `github` | GitHub issues, PRs and code (read-only via `X-MCP-Readonly`) | `GITHUB_PERSONAL_ACCESS_TOKEN` |
| `context7` | Up-to-date library documentation | `CONTEXT7_API_KEY` (free key at context7.com) |

All three live in `.mcp.example.json`; no MCP server is active until you enable it. The project file `.mcp.json` is read by the Claude Code CLI and the VS Code extension. Credentials are always referenced as `${VAR}` and expanded from the container environment, never written into the files.

To enable a server:

1. For `github`/`context7`, put the credential in `.devcontainer/.env.local` and rebuild the container, so the variable exists inside it.
2. Choose the scope:
   - **Shared with the team:** copy the server entries you want from `.mcp.example.json` into `mcpServers` in `.mcp.json` (or `cp .mcp.example.json .mcp.json` and delete the ones you don't use) and commit it. Each developer approves the servers on first use; `elixir-ls` is already pre-approved.
   - **Only for you:** add the server at local scope (stored in `~/.claude.json`, inside the volume). For JSON entries keep the single quotes, so `${...}` is saved as a reference and expanded by Claude Code at connect time:

     ```sh
     claude mcp add-json elixir-ls "$(jq -c '.mcpServers["elixir-ls"]' .mcp.example.json)" --scope local
     claude mcp add-json github '{"type":"http","url":"https://api.githubcopilot.com/mcp/","headers":{"Authorization":"Bearer ${GITHUB_PERSONAL_ACCESS_TOKEN}","X-MCP-Readonly":"true"}}' --scope local
     ```
3. Check with `claude mcp list` or `/mcp` inside Claude Code.

If a referenced variable is not set, `claude mcp list` warns `Missing environment variables: <VAR>` for that server and it can't authenticate; the other servers still load.

Phoenix projects can also use [Tidewave](https://hexdocs.pm/tidewave), an MCP server that runs inside the application. It is a project dependency, so the template does not add it.

## Customization

| To change | Where |
| --- | --- |
| Elixir and OTP pair | `make init-project`, then rebuild. To offer another pair, add its [official image tag](https://hub.docker.com/_/elixir) to `ELIXIR_OTP_KNOWN` in `.devcontainer/init/project.sh` |
| System packages | `.devcontainer/Dockerfile`; runtime libraries of the release in `Dockerfile` |
| A database or broker for development | A service in `.devcontainer/docker-compose.yml`, on the `devnet` network |
| Published ports | `ports` in `docker-compose.yml` and `forwardPorts` in `devcontainer.json` |
| Credo or Dialyzer rules | `mix credo gen.config`; `dialyzer:` in `mix.exs` |
| Editor extensions and settings | `customizations.vscode` in `devcontainer.json` |
| Debug configurations and tasks | `.vscode/launch.json`, `.vscode/tasks.json` |
| Agent rules, skills and roles | [MANUAL.md, section 10](MANUAL.md#10-extend-the-ai-setup) |

## Notes

- This is a personal template, meant to evolve over time
- Default shell inside the container is fish
- The published port listens only on the host's loopback interface
- The pairs offered by `make init-project` are tags of the official `elixir` image that receive patch releases on rebuild
- Official Claude Code references: [memory](https://code.claude.com/docs/en/memory), [settings](https://code.claude.com/docs/en/settings), [MCP](https://code.claude.com/docs/en/mcp), [skills](https://code.claude.com/docs/en/skills), [subagents](https://code.claude.com/docs/en/sub-agents), [hooks](https://code.claude.com/docs/en/hooks), [dev containers](https://code.claude.com/docs/en/devcontainer)

## License

[MIT](LICENSE). It covers this template; projects created from it can use another license, as long as the notice stays with the template files they keep.

---

Built to make Elixir development with AI agents easier.
