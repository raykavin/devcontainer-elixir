# Building blocks reference

Check this list before writing cross-cutting code or adding a dependency.
The template installs none of the optional packages: they are common choices,
not requirements. Follow what the project already uses, and confirm the current
API with `mix help`, `h Module.function` in IEx or the package's HexDocs.

## Included in Elixir and Erlang/OTP

| Concern | Use |
| --- | --- |
| State, concurrency, supervision | `GenServer`, `Task.Supervisor`, `Registry`, `DynamicSupervisor`, `PartitionSupervisor` |
| Shared in-memory data | `:ets`, `:persistent_term` (rarely changing values) |
| Explicit state machines | `:gen_statem` |
| Logging and events | `Logger` with metadata |
| Runtime configuration | `config/runtime.exs`, `Config`, `System.fetch_env!/1` |
| Command-line parsing | `OptionParser`; `mix escript.build` for a single-file executable |
| JSON | `JSON` (Elixir 1.18 and later) |
| Dates and durations | `DateTime`, `Date`, `Duration` |
| Hashing and encryption primitives | `:crypto` |
| Clustering primitives | `Node`, `:erpc`, `:pg` |
| Tests and coverage | `ExUnit`, `ExUnit.CaptureLog`, `mix test --cover` |
| Known vulnerabilities in packages | `mix hex.audit` |
| Deployment | `mix release` |

## Common packages, when the need exists

| Need | Package | Notes |
| --- | --- | --- |
| Web framework, LiveView | `phoenix`, `phoenix_live_view` | `make new TYPE=phoenix` |
| Small HTTP endpoint without a framework | `plug` + `bandit` | Health checks, webhooks |
| Relational database | `ecto_sql` + a driver (`postgrex`, `myxql`, `ecto_sqlite3`) | See `database-patterns.md` |
| HTTP client | `req` | Retries and JSON included |
| Persistent background jobs | `oban` | Needs a database |
| Event ingestion with back pressure | `broadway`, `gen_stage` | Kafka, SQS, RabbitMQ and other producers |
| Publish and subscribe | `phoenix_pubsub` | Works without Phoenix |
| Node discovery | `libcluster`, `dns_cluster` | |
| Metrics and tracing | `telemetry`, `opentelemetry` | |
| Option validation | `nimble_options` | Public library APIs |
| Mocks from behaviours | `mox` | Needs approval (`testing.md`) |
| Property tests | `stream_data` | |

AI agent platforms rarely need a framework: a supervised process per
conversation (`DynamicSupervisor` + `Registry`), `Task.Supervisor` for tool
calls, `req` for providers, and a store for state that must survive restarts.

## Rule for additions

State the need, the standard library alternative and why it is not enough, the
package's maintenance status, and its transitive dependencies
(`mix deps.tree`). High-impact dependencies need approval (`AGENTS.md`).
