defmodule MyAppWeb.HealthController do
  use Phoenix.Controller, formats: [:json]

  def index(conn, _params), do: json(conn, %{status: "ok"})

  def hello(conn, params) do
    json(conn, %{message: "Hello, #{Map.get(params, "name", "world")}!"})
  end
end
