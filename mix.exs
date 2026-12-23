defmodule AshGreenmask.MixProject do
  use Mix.Project

  @version "0.2.0"

  def project do
    [
      app: :ash_greenmask,
      version: @version,
      elixirc_paths: elixirc_paths(Mix.env()),
      elixir: "~> 1.20",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      package: package(),
      description: description(),
      docs: docs(),
      source_url: "https://github.com/lukegalea/ash_greenmask",
      homepage_url: "https://github.com/lukegalea/ash_greenmask"
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  def application, do: []

  defp deps do
    [
      # Test-only: the static checks behind test/serial_files_guard_test.exs.
      {:scoped_env, github: "lukegalea/scoped_env", tag: "v0.2.0", only: :test, runtime: false},
      {:ash, "~> 3.39"},
      {:ash_postgres, "~> 2.0"},
      {:spark, "~> 2.0"},
      {:igniter, "~> 0.6", only: [:dev, :test]},
      {:yaml_elixir, "~> 2.11"},
      {:simple_sat, "~> 0.1", only: [:dev, :test]},
      {:ex_doc, "~> 0.37", only: [:dev], runtime: false},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false}
    ]
  end

  defp package do
    [
      licenses: ["MIT"],
      links: %{
        "GitHub" => "https://github.com/lukegalea/ash_greenmask",
        "ADR 0032 (the decision)" =>
          "https://github.com/lukegalea/ash_enterprise/blob/main/docs/adr/0032-anonymization-config-is-generated.md",
        "Design plan" =>
          "https://github.com/lukegalea/ash_enterprise/blob/main/docs/plans/ash-greenmask.md"
      }
    ]
  end

  defp description do
    "Generate a greenmask config from your Ash resources, so a copy of production data is transformed by rules written beside each attribute."
  end

  defp docs do
    [
      main: "readme",
      extras: ["README.md", "docs/generation.md", "usage-rules.md", "LICENSE"]
    ]
  end
end
