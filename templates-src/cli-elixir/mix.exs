defmodule Wcl.MixProject do
  use Mix.Project

  def project do
    [
      app: :wcl,
      version: "0.1.0",
      elixir: "~> 1.15",
      escript: [main_module: Wcl.CLI],
      deps: []
    ]
  end

  def application do
    []
  end
end
