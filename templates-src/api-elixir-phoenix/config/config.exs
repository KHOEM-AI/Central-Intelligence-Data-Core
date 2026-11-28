import Config

config :my_app, MyAppWeb.Endpoint,
  adapter: Bandit.PhoenixAdapter,
  http: [ip: {0, 0, 0, 0}, port: String.to_integer(System.get_env("PORT") || "4000")],
  server: true,
  secret_key_base: System.get_env("SECRET_KEY_BASE") || String.duplicate("dev-only-key-", 8),
  render_errors: [formats: [json: MyAppWeb.ErrorJSON], layout: false]

config :phoenix, :json_library, Jason
