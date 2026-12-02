defmodule Bagdock do
  @moduledoc """
  Official Bagdock API client for Elixir.

  ## Authentication modes

      # API key
      client = Bagdock.client(api_key: "sk_live_...")

      # OAuth access token
      client = Bagdock.client(access_token: "eyJhbG...")

      # Client credentials (auto-fetches token)
      client = Bagdock.client(client_id: "oac_...", client_secret: "bdok_secret_...")
  """

  @default_base_url "https://api.bagdock.com/api/v1"

  @type client :: %{
          auth_mode: :api_key | :access_token | :client_credentials,
          static_token: String.t() | nil,
          token_manager: Bagdock.OAuth.TokenManager.t() | nil,
          base_url: String.t(),
          req: Req.Request.t()
        }

  @spec client(keyword()) :: client()
  def client(opts \\ []) do
    base_url = Keyword.get(opts, :base_url, @default_base_url)
    timeout = Keyword.get(opts, :timeout, 30_000)

    {auth_mode, static_token, token_manager} = resolve_auth(opts)

    initial_token = case auth_mode do
      :client_credentials ->
        {token, _tm} = Bagdock.OAuth.TokenManager.get_token(token_manager)
        token
      _ -> static_token
    end

    req =
      Req.new(
        base_url: base_url,
        headers: [
          {"authorization", "Bearer #{initial_token}"},
          {"content-type", "application/json"},
          {"user-agent", "bagdock-elixir/0.2.0"}
        ],
        receive_timeout: timeout,
        retry: :transient,
        max_retries: min(Keyword.get(opts, :max_retries, 3), 5)
      )

    %{
      auth_mode: auth_mode,
      static_token: static_token,
      token_manager: token_manager,
      base_url: base_url,
      req: req
    }
  end

  defp resolve_auth(opts) do
    cond do
      api_key = Keyword.get(opts, :api_key) ->
        {:api_key, api_key, nil}
      access_token = Keyword.get(opts, :access_token) ->
        {:access_token, access_token, nil}
      client_id = Keyword.get(opts, :client_id) ->
        client_secret = Keyword.fetch!(opts, :client_secret)
        scopes = Keyword.get(opts, :scopes)
        tm = Bagdock.OAuth.TokenManager.new(client_id, client_secret, scopes)
        {:client_credentials, nil, tm}
      true ->
        raise "Provide one of: :api_key, :access_token, or :client_id + :client_secret"
    end
  end

  defp resolve_token(client) do
    case client.auth_mode do
      :client_credentials ->
        {token, new_tm} = Bagdock.OAuth.TokenManager.get_token(client.token_manager)
        {token, %{client | token_manager: new_tm}}
      _ ->
        {client.static_token, client}
    end
  end

  @spec get(client(), String.t(), keyword()) :: {:ok, map()} | {:error, map()}
  def get(client, path, params \\ []) do
    {token, client} = resolve_token(client)
    req = Req.merge(client.req, headers: [{"authorization", "Bearer #{token}"}])

    req
    |> Req.get(url: path, params: params)
    |> handle_response()
  end

  @spec post(client(), String.t(), map()) :: {:ok, map()} | {:error, map()}
  def post(client, path, body \\ %{}) do
    {token, client} = resolve_token(client)
    req = Req.merge(client.req, headers: [{"authorization", "Bearer #{token}"}])

    req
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
