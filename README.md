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

## Configuration

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `api_key` | `String.t()` | — | **Required.** Your Bagdock API key |
| `base_url` | `String.t()` | `https://api.bagdock.com/api/v1` | API base URL |
| `timeout` | `integer()` | `30_000` | Request timeout in ms |

## License

MIT — see [LICENSE](LICENSE)
