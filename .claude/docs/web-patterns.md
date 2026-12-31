# Web patterns

Reference for `.claude/rules/web.md`. Examples use Phoenix. Read the section
you need, and prefer the conventions already in the project.

## Error tuple to HTTP status

The action returns the context's result; a fallback controller owns the mapping:

```elixir
def show(conn, %{"id" => id}) do
  with {:ok, invoice} <- Billing.fetch_invoice(conn.assigns.current_scope, id) do
    render(conn, :show, invoice: invoice)
  end
end
```

```elixir
defmodule MyAppWeb.FallbackController do
  use MyAppWeb, :controller

  def call(conn, {:error, :not_found}), do: error(conn, :not_found, :"404")
  def call(conn, {:error, :forbidden}), do: error(conn, :forbidden, :"403")

  def call(conn, {:error, %Ecto.Changeset{} = changeset}) do
    conn
    |> put_status(:unprocessable_entity)
    |> put_view(json: MyAppWeb.ChangesetJSON)
    |> render(:error, changeset: changeset)
  end

  defp error(conn, status, template) do
    conn |> put_status(status) |> put_view(json: MyAppWeb.ErrorJSON) |> render(template)
  end
end
```

An unlisted reason raises, which returns 500 and is logged. That is intended.

## Interface scope

| Concern | Owner |
| --- | --- |
| Contexts, schemas, migrations, processes, JSON controllers | Sirius |
| LiveViews, components, layouts, HEEx, hooks, CSS, interface text | Vega |
| Router, endpoint, `mix.exs`, `config/` | Coordinator, or the one writer named in the plan |

Agree on the context functions, their return values and the routes first.
Vega can then build against that contract while Sirius implements it.

## LiveView

```elixir
def mount(%{"id" => id}, _session, socket) do
  case Billing.fetch_invoice(socket.assigns.current_scope, id) do
    {:ok, invoice} ->
      if connected?(socket), do: Billing.subscribe(invoice)
      {:ok, assign(socket, invoice: invoice)}

    {:error, _reason} ->
      {:ok, socket |> put_flash(:error, gettext("Invoice not found")) |> push_navigate(to: ~p"/invoices")}
  end
end

def handle_event("approve", _params, socket) do
  # The context authorizes again: the event may not come from the rendered button
  case Billing.approve_invoice(socket.assigns.current_scope, socket.assigns.invoice) do
    {:ok, invoice} -> {:noreply, assign(socket, invoice: invoice)}
    {:error, :forbidden} -> {:noreply, put_flash(socket, :error, gettext("Not allowed"))}
  end
end
```

- Lists that grow: `stream/3` and `stream_insert/3`.
- Slow data: `assign_async/3` with `<.async_result>` for loading and failure.
- Navigation inside one LiveView: `push_patch` and `handle_params/3`.

## Accessibility checklist

- Buttons act, links navigate; no click handlers on plain `div`s.
- Every input has a label; errors are associated with their input.
- Focus is visible and moves sensibly after a modal opens or closes.
- Color is not the only signal, and contrast is sufficient in every theme.
- Layout works at 320 px width and with keyboard only.

## Outside Phoenix

A worker that needs one health or webhook route can supervise Bandit directly:

```elixir
{Bandit, plug: MyApp.HealthPlug, port: 4000}
```

Set `HEALTHCHECK_URL` for the production container in that case.
