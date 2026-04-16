```
  ----++                                ----++                    ---+++     
  ---+++                                ---++                     ---++      
 ----+---     -----     ---------  --------++ ------     -----   ----++----- 
 ---------+ --------++----------++--------+++--------+ --------++---++---++++
 ---+++---++ ++++---++---+++---++---+++---++---+++---++---++---++------++++  
----++ ---++--------++---++----++---++ ---++---++ ---+---++     -------++    
----+----+---+++---++---++----++---++----++---++---+++--++ --------+---++   
---------++--------+++--------+++--------++ -------+++ -------++---++----++  
 +++++++++   +++++++++- +++---++   ++++++++    ++++++    ++++++  ++++  ++++  
                     --------+++                                             
                       +++++++                                               
```

# bagdock

The official Elixir SDK for the Bagdock API — manage facilities, contacts, tenancies, invoices, marketplace listings, and loyalty programs with idiomatic `{:ok, result}` / `{:error, reason}` tuples.

[![Hex.pm](https://img.shields.io/hexpm/v/bagdock.svg)](https://hex.pm/packages/bagdock)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

## Install

Add to your `mix.exs`:

```elixir
def deps do
  [{:bagdock, "~> 0.1"}]
end
```

## Quick start

```elixir
client = Bagdock.client("sk_live_...")

# List operator facilities
{:ok, facilities} = Bagdock.Operator.list_facilities(client)

# Create a contact
{:ok, contact} = Bagdock.Operator.create_contact(client, %{
  email: "jane@example.com",
  first_name: "Jane",
  last_name: "Doe"
})

# Search marketplace
{:ok, results} = Bagdock.Marketplace.search(client, city: "London", size: "medium")
```

## API reference

### `Bagdock.Operator`

| Function | Description |
|----------|-------------|
| `list_facilities(client, params \\\\ [])` | List facilities |
| `get_facility(client, id)` | Get a facility |
| `list_contacts(client, params \\\\ [])` | List contacts |
| `create_contact(client, data)` | Create a contact |
| `list_listings(client, params \\\\ [])` | List listings |
| `list_tenancies(client, params \\\\ [])` | List tenancies |
| `list_units(client, params \\\\ [])` | List units |
| `list_invoices(client, params \\\\ [])` | List invoices |

### `Bagdock.Marketplace`

| Function | Description |
|----------|-------------|
| `search(client, params \\\\ [])` | Search marketplace locations |
| `get_listing(client, id)` | Get a listing |
| `create_rental(client, data)` | Create a rental |
| `get_rental(client, id)` | Get a rental |

### `Bagdock.Loyalty`

| Function | Description |
|----------|-------------|
| `list_members(client, params \\\\ [])` | List loyalty members |
| `get_member(client, id)` | Get a member |
| `award_points(client, data)` | Award points |
| `list_rewards(client, params \\\\ [])` | List rewards |

## Error handling

```elixir
case Bagdock.Operator.get_facility(client, "fac_nonexistent") do
  {:ok, facility} -> IO.inspect(facility)
  {:error, %{status: status, code: code, message: msg}} ->
    IO.puts("API error #{status}: #{code} — #{msg}")
end
```

## Authentication

The SDK supports three authentication modes: API keys, OAuth access tokens, and OAuth2 client credentials.

### API key

```elixir
client = Bagdock.client(api_key: "sk_live_...")
```

### OAuth access token

```elixir
client = Bagdock.client(access_token: "eyJhbGciOiJSUzI1NiIs...")
```

### Client credentials

```elixir
client = Bagdock.client(
  client_id: "oac_your_client_id",
  client_secret: "bdok_secret_your_secret",
  scopes: ["facilities:read", "contacts:read"]
)
```

### OAuth2 helpers

Use `Bagdock.OAuth` for authorization code (PKCE), token exchange, and device flow. For external integrations, Bagdock **connect webviews** open OAuth for access control, security, and insurance without you reimplementing the full redirect flow—use these helpers when your app drives the OAuth dance directly (for example, server-side or native clients).

```elixir
alias Bagdock.OAuth

pkce = OAuth.generate_pkce()
url = OAuth.build_authorize_url(
  client_id: "oac_...",
  redirect_uri: "https://your-app.com/callback",
  code_challenge: pkce.code_challenge,
  scope: "openid contacts:read"
)

{:ok, tokens} = OAuth.exchange_code(
  client_id: "oac_...",
  code: code,
  redirect_uri: "https://your-app.com/callback",
  code_verifier: pkce.code_verifier
)

{:ok, device} = OAuth.device_authorize(client_id: "bagdock-cli", scope: "developer:read")
IO.puts("Open #{Map.get(device, "verification_uri")} and enter: #{Map.get(device, "user_code")}")
{:ok, device_tokens} = OAuth.poll_device_token(client_id: "bagdock-cli", device_code: device["device_code"])
```

## Configuration

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `api_key` | `String.t()` | — | Bagdock API key (API key auth) |
| `access_token` | `String.t()` | — | OAuth access token |
| `client_id` | `String.t()` | — | OAuth2 client ID (use with `client_secret` and `scopes`) |
| `client_secret` | `String.t()` | — | OAuth2 client secret |
| `scopes` | `list(String.t())` | — | OAuth2 scopes for client credentials |
| `base_url` | `String.t()` | `https://api.bagdock.com/api/v1` | API base URL |
| `timeout` | `integer()` | `30_000` | Request timeout in ms |

Provide one authentication method: `api_key`, `access_token`, or client credentials (`client_id`, `client_secret`, `scopes`).

## Documentation

- [Full documentation](https://bagdock.com/docs)
- [Elixir SDK quickstart](https://bagdock.com/docs/sdks/elixir)
- [API reference](https://bagdock.com/docs/api)
- [OAuth2 / OIDC guide](https://bagdock.com/docs/auth/oauth2)

## License

MIT — see [LICENSE](LICENSE)
