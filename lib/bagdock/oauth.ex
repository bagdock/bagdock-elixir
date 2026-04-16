defmodule Bagdock.OAuth do
  @moduledoc """
  OAuth2/OIDC helpers for the Bagdock SDK.

  Provides PKCE generation, authorization URL building, token exchange,
  refresh, revocation, introspection, and device code flow support.
  """

  @default_issuer "https://api.bagdock.com"
  @device_code_grant_type "urn:ietf:params:oauth:grant-type:device_code"

  # ---------------------------------------------------------------------------
  # PKCE (RFC 7636)
  # ---------------------------------------------------------------------------

  @spec generate_pkce() :: %{code_verifier: String.t(), code_challenge: String.t()}
  def generate_pkce do
    verifier_bytes = :crypto.strong_rand_bytes(32)
    code_verifier = Base.url_encode64(verifier_bytes, padding: false)
    digest = :crypto.hash(:sha256, code_verifier)
    code_challenge = Base.url_encode64(digest, padding: false)
    %{code_verifier: code_verifier, code_challenge: code_challenge}
  end

  # ---------------------------------------------------------------------------
  # Authorize URL
  # ---------------------------------------------------------------------------

  @spec build_authorize_url(keyword()) :: String.t()
  def build_authorize_url(opts) do
    issuer = Keyword.get(opts, :issuer, @default_issuer)
    params = %{
      "client_id" => Keyword.fetch!(opts, :client_id),
      "redirect_uri" => Keyword.fetch!(opts, :redirect_uri),
      "response_type" => "code",
      "code_challenge" => Keyword.fetch!(opts, :code_challenge),
      "code_challenge_method" => Keyword.get(opts, :code_challenge_method, "S256")
    }
    params = if s = Keyword.get(opts, :scope), do: Map.put(params, "scope", s), else: params
    params = if s = Keyword.get(opts, :state), do: Map.put(params, "state", s), else: params

    "#{String.trim_trailing(issuer, "/")}/oauth2/authorize?#{URI.encode_query(params)}"
  end

  # ---------------------------------------------------------------------------
  # Token exchange
  # ---------------------------------------------------------------------------

  @spec exchange_code(keyword()) :: {:ok, map()} | {:error, map()}
  def exchange_code(opts) do
    issuer = Keyword.get(opts, :issuer, @default_issuer)
    data = %{
      "grant_type" => "authorization_code",
      "client_id" => Keyword.fetch!(opts, :client_id),
      "code" => Keyword.fetch!(opts, :code),
      "redirect_uri" => Keyword.fetch!(opts, :redirect_uri),
      "code_verifier" => Keyword.fetch!(opts, :code_verifier)
    }
    data = if s = Keyword.get(opts, :client_secret), do: Map.put(data, "client_secret", s), else: data
    post_form("#{String.trim_trailing(issuer, "/")}/oauth2/token", data)
  end

  @spec refresh_token(keyword()) :: {:ok, map()} | {:error, map()}
  def refresh_token(opts) do
    issuer = Keyword.get(opts, :issuer, @default_issuer)
    data = %{
      "grant_type" => "refresh_token",
      "client_id" => Keyword.fetch!(opts, :client_id),
      "refresh_token" => Keyword.fetch!(opts, :refresh_token)
    }
    data = if s = Keyword.get(opts, :client_secret), do: Map.put(data, "client_secret", s), else: data
    post_form("#{String.trim_trailing(issuer, "/")}/oauth2/token", data)
  end

  @spec revoke_token(keyword()) :: :ok | {:error, map()}
  def revoke_token(opts) do
    issuer = Keyword.get(opts, :issuer, @default_issuer)
    data = %{"token" => Keyword.fetch!(opts, :token)}
    data = if h = Keyword.get(opts, :token_type_hint), do: Map.put(data, "token_type_hint", h), else: data

    case post_form("#{String.trim_trailing(issuer, "/")}/oauth2/token/revoke", data) do
      {:ok, _} -> :ok
      error -> error
    end
  end

  @spec introspect_token(keyword()) :: {:ok, map()} | {:error, map()}
  def introspect_token(opts) do
    issuer = Keyword.get(opts, :issuer, @default_issuer)
    data = %{"token" => Keyword.fetch!(opts, :token)}
    data = if h = Keyword.get(opts, :token_type_hint), do: Map.put(data, "token_type_hint", h), else: data
    post_form("#{String.trim_trailing(issuer, "/")}/oauth2/token/introspect", data)
  end

  # ---------------------------------------------------------------------------
  # Device Authorization (RFC 8628)
  # ---------------------------------------------------------------------------

  @spec device_authorize(keyword()) :: {:ok, map()} | {:error, map()}
  def device_authorize(opts) do
    issuer = Keyword.get(opts, :issuer, @default_issuer)
    data = %{"client_id" => Keyword.fetch!(opts, :client_id)}
    data = if s = Keyword.get(opts, :scope), do: Map.put(data, "scope", s), else: data
    post_form("#{String.trim_trailing(issuer, "/")}/oauth2/device/authorize", data)
  end

  @spec poll_device_token(keyword()) :: {:ok, map()} | {:error, map()}
  def poll_device_token(opts) do
    issuer = Keyword.get(opts, :issuer, @default_issuer)
    interval = Keyword.get(opts, :interval, 5) * 1_000
    timeout = Keyword.get(opts, :timeout, 600) * 1_000
    deadline = System.monotonic_time(:millisecond) + timeout

    data = %{
      "grant_type" => @device_code_grant_type,
      "client_id" => Keyword.fetch!(opts, :client_id),
      "device_code" => Keyword.fetch!(opts, :device_code)
    }
    data = if s = Keyword.get(opts, :client_secret), do: Map.put(data, "client_secret", s), else: data

    do_poll(
      "#{String.trim_trailing(issuer, "/")}/oauth2/token",
      data, interval, deadline
    )
  end

  defp do_poll(url, data, interval, deadline) do
    if System.monotonic_time(:millisecond) >= deadline do
      {:error, %{error: "expired_token", error_description: "Device authorization timed out"}}
    else
      Process.sleep(interval)
      case post_form(url, data) do
        {:ok, body} ->
          {:ok, body}
        {:error, %{"error" => "authorization_pending"}} ->
          do_poll(url, data, interval, deadline)
        {:error, %{"error" => "slow_down"}} ->
          do_poll(url, data, interval + 5_000, deadline)
        error ->
          error
      end
    end
  end

  # ---------------------------------------------------------------------------
  # Internal HTTP helper
  # ---------------------------------------------------------------------------

  defp post_form(url, data) do
    case Req.post(url, form: data) do
      {:ok, %Req.Response{status: status, body: body}} when status < 400 ->
        {:ok, body}
      {:ok, %Req.Response{status: status, body: body}} ->
        {:error, body}
      {:error, reason} ->
        {:error, %{"error" => "network_error", "error_description" => inspect(reason)}}
    end
  end
end

defmodule Bagdock.OAuth.TokenManager do
  @moduledoc false

  @default_issuer "https://api.bagdock.com"

  defstruct [:client_id, :client_secret, :scopes, :token_url, :access_token, :expires_at]

  def new(client_id, client_secret, scopes \\ nil, issuer \\ @default_issuer) do
    %__MODULE__{
      client_id: client_id,
      client_secret: client_secret,
      scopes: scopes,
      token_url: "#{String.trim_trailing(issuer, "/")}/oauth2/token",
      access_token: nil,
      expires_at: 0
    }
  end

  def get_token(%__MODULE__{access_token: token, expires_at: exp} = tm) when not is_nil(token) do
    if System.monotonic_time(:second) < exp do
      {token, tm}
    else
      fetch_token(tm)
    end
  end
  def get_token(tm), do: fetch_token(tm)

  def invalidate(tm), do: %{tm | access_token: nil, expires_at: 0}

  defp fetch_token(tm) do
    data = %{
      "grant_type" => "client_credentials",
      "client_id" => tm.client_id,
      "client_secret" => tm.client_secret
    }
    data = if tm.scopes && tm.scopes != [], do: Map.put(data, "scope", Enum.join(tm.scopes, " ")), else: data

    case Req.post(tm.token_url, form: data) do
      {:ok, %Req.Response{status: status, body: body}} when status < 400 ->
        token = body["access_token"]
        expires_in = body["expires_in"] || 3600
        expires_at = System.monotonic_time(:second) + expires_in - 60
        {token, %{tm | access_token: token, expires_at: expires_at}}
      {:ok, %Req.Response{body: body}} ->
        raise "OAuth token fetch failed: #{inspect(body)}"
      {:error, reason} ->
        raise "OAuth token fetch failed: #{inspect(reason)}"
    end
  end
end
