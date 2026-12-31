# OTP patterns

Reference for `.claude/rules/otp.md`. Read the section you need.

## Functional core, process shell

Keep the rules in a pure module and let the process own only state and timing.

```elixir
defmodule MyApp.RateLimit do
  @moduledoc "Pure token bucket."
  defstruct [:capacity, :tokens]

  def new(capacity), do: %__MODULE__{capacity: capacity, tokens: capacity}

  def take(%__MODULE__{tokens: 0} = bucket), do: {{:error, :limited}, bucket}
  def take(%__MODULE__{tokens: n} = bucket), do: {:ok, %{bucket | tokens: n - 1}}

  def refill(%__MODULE__{capacity: capacity} = bucket), do: %{bucket | tokens: capacity}
end

defmodule MyApp.RateLimiter do
  @moduledoc "Serializes access to a `MyApp.RateLimit`."
  use GenServer

  alias MyApp.RateLimit

  def start_link(opts) do
    {name, opts} = Keyword.pop(opts, :name, __MODULE__)
    GenServer.start_link(__MODULE__, opts, name: name)
  end

  def take(server \\ __MODULE__), do: GenServer.call(server, :take)

  @impl true
  def init(opts) do
    interval = Keyword.get(opts, :interval, 1_000)
    Process.send_after(self(), :refill, interval)
    {:ok, %{bucket: RateLimit.new(Keyword.fetch!(opts, :capacity)), interval: interval}}
  end

  @impl true
  def handle_call(:take, _from, state) do
    {reply, bucket} = RateLimit.take(state.bucket)
    {:reply, reply, %{state | bucket: bucket}}
  end

  @impl true
  def handle_info(:refill, state) do
    Process.send_after(self(), :refill, state.interval)
    {:noreply, %{state | bucket: RateLimit.refill(state.bucket)}}
  end
end
```

`MyApp.RateLimit` is tested without processes. The server takes its name as
an option, so tests start private instances with `start_supervised!/1`.

## Supervision tree

```elixir
children = [
  {Registry, keys: :unique, name: MyApp.Registry},
  {Task.Supervisor, name: MyApp.TaskSupervisor},
  {DynamicSupervisor, name: MyApp.SessionSupervisor},
  {MyApp.RateLimiter, capacity: 100}
]

Supervisor.start_link(children, strategy: :one_for_one, name: MyApp.Supervisor)
```

| Relation between children | Strategy |
| --- | --- |
| Independent | `:one_for_one` |
| Later children depend on earlier ones | `:rest_for_one` |
| Children share state and cannot run apart | `:one_for_all` |

Group children that fail together under their own supervisor, so a crash loop
in one area does not exhaust the restart budget of the whole application.

## One process per entity

```elixir
def via(id), do: {:via, Registry, {MyApp.Registry, id}}

def ensure_started(id) do
  case DynamicSupervisor.start_child(MyApp.SessionSupervisor, {MyApp.Session, id}) do
    {:ok, pid} -> {:ok, pid}
    {:error, {:already_started, pid}} -> {:ok, pid}
    {:error, reason} -> {:error, reason}
  end
end
```

Give idle processes a way to stop (`{:noreply, state, timeout}` and
`restart: :transient`). Registry names are local to one node.

## Concurrent work

- Bounded fan-out over a list:
  `Task.Supervisor.async_stream_nolink(MyApp.TaskSupervisor, items, &fetch/1, max_concurrency: 10, timeout: 5_000, on_timeout: :kill_task)`.
- Inside a GenServer: start with `Task.Supervisor.async_nolink/2`, keep the
  reference, handle `{ref, result}` (then `Process.demonitor(ref, [:flush])`)
  and `{:DOWN, ref, :process, _pid, reason}`.

## Event processing

- Ask for data instead of accepting pushes when the producer can be faster
  than the consumer: GenStage or Broadway provide demand, batching and
  acknowledgement.
- Process each message idempotently. Acknowledge after the effect is stored.
- Route messages that keep failing somewhere visible instead of retrying forever.

## Umbrella projects

Use an umbrella for applications that are deployed or configured separately
but versioned together. For code organization alone, contexts in one
application are simpler. Applications depend on each other through
`{:core, in_umbrella: true}`, share one lock file and configuration, and must
not have cycles. Releases are declared in the root `mix.exs`:

```elixir
releases: [
  platform: [applications: [core: :permanent, site_web: :permanent]]
]
```

Run a task for one application with `mix do --app core test`.
