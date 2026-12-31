# Deploy configuration

## Make targets

| Target | Runs | Variables |
| --- | --- | --- |
| `make build` | `scripts/sh/build.sh $(PROJECT_NAME) $(VERSION) $(ELIXIR_OTP)` → `docker build` | `PROJECT_NAME` (default `my-app`), `VERSION` (default `1.0.0`), `ELIXIR_OTP` (read from `docker-compose.yml`), `RELEASE_NAME` (environment, optional) |
| `make deploy` | `scripts/sh/deploy.sh $(PROJECT_NAME) $(VERSION)` → `docker push <image>:<version>` | `PROJECT_NAME`, `VERSION` |

`VERSION` tags the image. The release version comes from `mix.exs`; keep both
aligned.

## Image (`Dockerfile`)

- Build stage `elixir:<pair>-slim`: locked production dependencies, compile,
  Phoenix assets when the project defines `assets.deploy`, `mix release`.
- Runtime stage `debian:trixie-slim`, non-root user `app` (uid/gid 1001),
  release in `/app`, timezone from `TZ`. Erlang is inside the release.
- `/app/bin/app` is a link to the release command, whatever its name. The
  entrypoint is that command with `start` as default argument:

  ```sh
  docker run --rm <image> eval "MyApp.Release.migrate()"
  docker exec -it <container> /app/bin/app remote
  ```

- `PHX_SERVER=true` starts Phoenix endpoints; other releases ignore it.
- `HEALTHCHECK` asks the node for its process ID. With `HEALTHCHECK_URL` set
  it requests that URL instead.

## Runtime environment

| Variable | When |
| --- | --- |
| Variables read by `config/runtime.exs` | Always; for Phoenix `SECRET_KEY_BASE`, `PHX_HOST`, `PORT`, and `DATABASE_URL` with Ecto |
| `RELEASE_COOKIE` | Always with distribution enabled. The generated cookie is stored in the image |
| `RELEASE_DISTRIBUTION`, `RELEASE_NODE` | Clusters (`name`), or `none` to disable distribution and remote commands |

## Registry naming

`deploy.sh` pushes `<PROJECT_NAME>:<VERSION>` exactly as built, which targets
Docker Hub. To push elsewhere, include the registry in the name of both calls:

```sh
make build  PROJECT_NAME=registry.example.com/team/my-app VERSION=1.2.0
make deploy PROJECT_NAME=registry.example.com/team/my-app VERSION=1.2.0
```

## Pre-flight checks

- [ ] `/validate` passed for the commit being built; working tree clean.
- [ ] `mix.lock` is committed.
- [ ] Umbrella: the release is declared in the root `mix.exs`.
- [ ] Migrations of this version are compatible with the running version.
- [ ] No secrets in the build context (`.dockerignore` excludes
      `.devcontainer/`, `.env*` and `config/*.secret.exs`) and none read at
      compile time.
- [ ] The version tag was never pushed before.
