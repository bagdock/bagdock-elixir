defmodule Bagdock.MixProject do
  use Mix.Project

  @version "0.2.0"
  @source_url "https://github.com/bagdock/bagdock-elixir"

  def project do
    [
      app: :bagdock,
      version: @version,
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      package: package(),
      docs: docs(),
      description: "Official Bagdock API client for Elixir",
      source_url: @source_url,
      homepage_url: "https://docs.bagdock.com/sdks/elixir"
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end

  defp deps do
    [
      {:req, "~> 0.5"},
      {:jason, "~> 1.4"},
      {:ex_doc, "~> 0.31", only: :dev, runtime: false}
    ]
  end

  defp package do
    [
      licenses: ["MIT"],
      links: %{
        "GitHub" => @source_url,
        "Docs" => "https://docs.bagdock.com/sdks/elixir"
      }
    ]
  end

  defp docs do
    [
      main: "Bagdock",
      source_ref: "v#{@version}",
      source_url: @source_url
    ]
  end
end
