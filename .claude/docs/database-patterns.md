# Persistence patterns

Reference for `.claude/rules/database.md`. Examples use Ecto. Read the section
you need.

## Choosing storage

- Process state or ETS: data that can be rebuilt after a restart.
- A relational database through Ecto: durable domain data.
- An embedded schema or a plain struct: validation without persistence.

The template ships no database service. Add one to
`.devcontainer/docker-compose.yml` for the project, or point the repository
configuration at an external host.

## Changesets per operation

```elixir
def registration_changeset(user, attrs) do
  user
  |> cast(attrs, [:email, :name])
  |> validate_required([:email])
  |> unique_constraint(:email)
end

def role_changeset(user, role), do: change(user, role: role)
```

`role` is never in a `cast` list that receives external input.

## Transactions

```elixir
Ecto.Multi.new()
|> Ecto.Multi.insert(:order, Order.changeset(%Order{}, attrs))
|> Ecto.Multi.update_all(:stock, stock_query(attrs), inc: [quantity: -1])
|> Repo.transact()
|> case do
  {:ok, %{order: order}} -> {:ok, order}
  {:error, _step, reason, _changes} -> {:error, reason}
end
```

`Repo.transact/2` with a function suits steps that depend on each other and
read well as a `with`. Send messages and call external services after commit.
When losing them is not acceptable, store a job in the same transaction.

## Write idempotency

| Need | Pattern |
| --- | --- |
| Ignore duplicates | `Repo.insert(cs, on_conflict: :nothing, conflict_target: :key)` |
| Upsert | `on_conflict: {:replace, [:name, :updated_at]}, conflict_target: :key` |
| Concurrent updates of one row | `optimistic_lock/2`, or `lock: "FOR UPDATE"` in a transaction |

`on_conflict: :nothing` returns a struct without the stored id on conflict;
query for it when the caller needs the record.

## Reads

- `Repo.preload/2` or a join with `preload` in the query. Compare the number of
  queries in the log when adding a list.
- `Repo.stream/2` inside a transaction for exports.

## Migrations in a release

```elixir
defmodule MyApp.Release do
  @app :my_app

  def migrate do
    Application.ensure_all_started(:ssl)
    Application.ensure_loaded(@app)

    for repo <- Application.fetch_env!(@app, :ecto_repos) do
      {:ok, _, _} = Ecto.Migrator.with_repo(repo, &Ecto.Migrator.run(&1, :up, all: true))
    end
  end
end
```

Run it as a separate step before the new version starts:
`docker run --rm ... <image> eval "MyApp.Release.migrate()"`.

Indexes on large PostgreSQL tables: `@disable_ddl_transaction true`,
`@disable_migration_lock true` and `create index(..., concurrently: true)` in
a migration of its own.

## Tests

`Ecto.Adapters.SQL.Sandbox` lets tests run with `async: true`. Processes
started by the test need `Sandbox.allow/3` or shared mode.
