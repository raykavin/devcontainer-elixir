defmodule MyAppTest do
  use ExUnit.Case, async: true

  doctest MyApp

  test "greets the world by default" do
    assert MyApp.hello() == "Hello, World!"
  end

  test "greets the given name" do
    assert MyApp.hello("Elixir") == "Hello, Elixir!"
  end
end
