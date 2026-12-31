---
paths:
  - "Dockerfile"
  - ".dockerignore"
  - "Makefile"
  - "scripts/**"
  - ".devcontainer/**"
  - ".credo.exs"
  - "rel/**"
  - ".github/**"
  - ".gitlab-ci.yml"
---

# Build, scripts and environment rules

## Makefile and scripts

- The Makefile is the task entry point; non-trivial targets delegate to
  `scripts/sh/*.sh`. Every path a script references must exist.
- The Makefile orchestrates initialization and the scripts do the work:
  `make init` runs the host steps in `.devcontainer/init/` and `make setup`
  the container steps in `.devcontainer/setup/`. Keep one concern per
  script, each runnable alone through its `init-<name>` or `setup-<name>`
  target, and declare real dependencies as prerequisites.
- `make build`/`make deploy` need Docker, which is not available inside the
  dev container; run them on the host.

## Production image (`Dockerfile`)

- Multi-stage: `mix release` on `elixir:<pair>-slim`, runtime on
  `debian:trixie-slim`, non-root user. Both stages use glibc, because NIFs
  compiled for one libc don't load on the other. `make build` passes the
  Elixir and OTP pair selected for the dev container.
- `scripts/sh/release.sh` holds the release steps for the image and for `make
  release`. Keep it independent of frameworks: Phoenix assets are built only
  when the project defines the `assets.deploy` alias.
- Every `COPY` source must exist and must not be excluded by `.dockerignore`.
- The health check asks the running node for its process ID, or requests
  `HEALTHCHECK_URL` when it is set.
- Never copy secrets into an image. Runtime settings are environment
  variables read by `config/runtime.exs`.

## Static analysis configuration

- Credo and Dialyzer run with their defaults. Add `.credo.exs` or
  `.dialyzer_ignore.exs` only for a concrete need, with the reason in a comment.

## Dev container

- `.devcontainer/devcontainer.json`, `docker-compose.yml` and `.env.example`
  are versioned; `.env.local` holds personal values and is gitignored.
  `containerEnv` overrides `env_file`, so personal values never go in
  `containerEnv`.
- Named volumes `~/.mix`, `~/.hex` and `~/.claude` persist across rebuilds;
  never delete them. `MIX_HOME` is a directory per Elixir and OTP pair, because
  archives and PLTs built for one pair can fail on another.
- Offer only pairs supported by both Elixir and ElixirLS in
  `.devcontainer/init/project.sh`.
- Lifecycle steps must be idempotent: `make setup` (`postCreateCommand`,
  once per container), `post-start.sh` (every start), and every
  `.devcontainer/setup/` step, which skips work already done. AI tooling
  and Ruflo never fail `make setup`. Setup targets refuse to run outside a
  container.
- The `.devcontainer/init/` steps run on the host and must only need `make`,
  POSIX `sh` and standard Unix utilities (`sed`, `grep`, `od`, `mktemp`);
  everything else is installed inside the container. Each step offers the
  current values as defaults and edits only its own files. Check them with
  `sh .devcontainer/test-init.sh`.

## CI/CD

- Changes to the production build or deploy pipeline require approval.
