defmodule MyApp do
  @moduledoc """
  Starter application. Replace it with your own project.
  """

  @doc """
  Returns a greeting.

  ## Examples

      iex> MyApp.hello()
      "Hello, World!"

      iex> MyApp.hello("Elixir")
      "Hello, Elixir!"

  """
  @spec hello(String.t()) :: String.t()
  def hello(name \\ "World") when is_binary(name), do: "Hello, #{name}!"
end
