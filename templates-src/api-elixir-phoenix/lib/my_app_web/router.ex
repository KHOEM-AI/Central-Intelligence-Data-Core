defmodule MyAppWeb.Router do
  use Phoenix.Router

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", MyAppWeb do
    pipe_through :api

    get "/health", HealthController, :index
    get "/api/hello", HealthController, :hello
  end
end
