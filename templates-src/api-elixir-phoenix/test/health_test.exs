defmodule MyAppWeb.HealthTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  @endpoint MyAppWeb.Endpoint

  test "GET /health" do
    conn = get(build_conn(), "/health")
    assert json_response(conn, 200) == %{"status" => "ok"}
  end
end
