defmodule Bagdock do
  @moduledoc """
  Official Bagdock API client for Elixir.

  ## Usage

      client = Bagdock.client("sk_live_...")
      {:ok, facilities} = Bagdock.Operator.list_facilities(client)
  """

  @default_base_url "https://api.bagdock.com/api/v1"

  @type client :: %{
          api_key: String.t(),
          base_url: String.t(),
          req: Req.Request.t()
        }

  @spec client(String.t(), keyword()) :: client()
  def client(api_key, opts \\ []) do
    base_url = Keyword.get(opts, :base_url, @default_base_url)
    timeout = Keyword.get(opts, :timeout, 30_000)

    req =
      Req.new(
        base_url: base_url,
        headers: [
          {"authorization", "Bearer #{api_key}"},
          {"content-type", "application/json"},
          {"user-agent", "bagdock-elixir/0.1.0"}
        ],
        receive_timeout: timeout,
        retry: :transient,
        max_retries: 2
      )

    %{api_key: api_key, base_url: base_url, req: req}
  end

  @spec get(client(), String.t(), keyword()) :: {:ok, map()} | {:error, map()}
  def get(client, path, params \\ []) do
    client.req
    |> Req.get(url: path, params: params)
    |> handle_response()
  end

  @spec post(client(), String.t(), map()) :: {:ok, map()} | {:error, map()}
  def post(client, path, body \\ %{}) do
    client.req
    |> Req.post(url: path, json: body)
    |> handle_response()
  end

  defp handle_response({:ok, %Req.Response{status: status, body: body}})
       when status in 200..299 do
    {:ok, body}
  end

  defp handle_response({:ok, %Req.Response{status: status, body: body}}) do
    {:error,
     %{
       status: status,
       code: Map.get(body, "code", "unknown_error"),
       message: Map.get(body, "message", "Request failed")
     }}
  end

  defp handle_response({:error, reason}) do
    {:error, %{status: 0, code: "network_error", message: inspect(reason)}}
  end
end
