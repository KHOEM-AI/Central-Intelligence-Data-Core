defmodule AppTest do
  use ExUnit.Case
  test "greet", do: assert(App.greet("A") == "Hello, A")
end
