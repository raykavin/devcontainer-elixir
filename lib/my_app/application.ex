defmodule MyApp.Application do
  @moduledoc false

  use Application

  require Logger

  @impl true
  def start(_type, _args) do
    # Add supervised processes here, for example: {MyApp.Worker, arg}
    children = []

    Logger.info(MyApp.hello())

    Supervisor.start_link(children, strategy: :one_for_one, name: MyApp.Supervisor)
  end
end
