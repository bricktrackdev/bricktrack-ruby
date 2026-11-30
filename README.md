# BrickTrack Ruby SDK

The official Ruby SDK for the [BrickTrack](https://www.bricktrack.dev) LEGO price tracking API.

Track LEGO set prices with a scheduled watchlist, price history and alerts.

The SDK exposes **9 methods**, one per documented endpoint, plus `clear_target_price` and a generic `request`. It only uses the Ruby standard library.

## Requirements

- Ruby 3.1 or newer

## Installation

```sh
gem install bricktrack
```

Or in your `Gemfile`:

```ruby
gem "bricktrack"
```

## Get your API key

[Sign up for BrickTrack](https://www.bricktrack.dev/signup) or sign in, then copy your API key from the [dashboard](https://www.bricktrack.dev/app). The client reads `ENV["BRICKTRACK_API_KEY"]` when no key is passed.

## Quick start

```ruby
require "bricktrack"

client = BrickTrack::Client.new(api_key: ENV.fetch("BRICKTRACK_API_KEY"))
response = client.search_sets(query: "millennium falcon")
puts response.data
```

Keyword arguments use the parameter names of the [API reference](https://www.bricktrack.dev/docs). Unknown names raise `BrickTrack::SerializationError`; use `request` for undocumented parameters.

## HTTP methods

Each method uses the HTTP verb of its endpoint. `GET` and `DELETE` send parameters in the query string; `POST` and `PATCH` send them as a JSON body, except `wait` on `/products/{id}/check`, which stays in the query string. `nil` values are never sent, so `update_product(target_price: nil)` leaves the target price as it is; `client.clear_target_price(id: product_id)` removes it (it sends `PATCH /products/{id}` with `{"target_price": null}`).

`nil` values are omitted, `false` and `0` are sent, and arrays repeat the parameter name.

## Any endpoint

```ruby
response = client.request("GET", "/account")
```

## Errors

```ruby
begin
  client.search_sets(query: "millennium falcon")
rescue BrickTrack::APIError => e
  warn "HTTP #{e.status}: #{e.message}"
end
```

| Error | When |
| --- | --- |
| `BrickTrack::ConfigurationError` | Missing API key, invalid options or unsupported method. |
| `BrickTrack::SerializationError` | A required parameter is missing, unknown or can't be sent. |
| `BrickTrack::TransportError` | Network failure or timeout. |
| `BrickTrack::APIError` | Non-2xx status (`status`, `error_code`, `error_message`, `response_body`, `raw_response`). `error_code` is the API's `error.code`, such as `"insufficient_credits"` or `"product_limit"`, or `nil` when the body has none. |
| `BrickTrack::ResponseDecodingError` | A success response could not be decoded. |

All of them inherit from `BrickTrack::Error`.

## Retries

Requests are retried up to 3 times after a network error, a `408`, `500`, `502`, `503` or `504`. Other statuses, such as `400`, `401`, `402`, `404` or `429`, and client-side timeouts are not retried: the API's rate limits last until the hour (or the day) is over, and on the free plan every retry would count as a request. The delay starts at 1 second and grows 1.5× per retry (capped at 30 seconds); a `Retry-After` header wins.

```ruby
client = BrickTrack::Client.new(max_retries: 5, retry_delay: 0.5)
client.search_sets(query: "millennium falcon", request_options: { max_retries: 0 }) # one request without retries
```

## Batch requests

`batch` runs the block for every item on 10 threads (`concurrency:`) and returns one `BatchResult` per item, in input order. A failing item never stops the others.

```ruby
inputs = ["millennium falcon", "titanic", "botanical"]
results = client.batch(inputs, concurrency: 5) { |value| client.search_sets(query: value) }
results.each do |result|
  if result.ok?
    puts result.value.data
  else
    warn "#{inputs[result.index]}: #{result.error.message}"
  end
end
```

| Constant | Default | Description |
| --- | --- | --- |
| `BrickTrack::Client::DEFAULT_CONCURRENCY` | `10` | Tasks run at the same time by batch |
| `BrickTrack::Client::DEFAULT_TIMEOUT` | `120` | Request timeout (seconds) |
| `BrickTrack::Client::MAX_RETRIES` | `3` | Retry attempts after a network error, a 408/5xx |
| `BrickTrack::Client::RETRY_BACKOFF_FACTOR` | `1.5` | Exponential backoff multiplier |
| `BrickTrack::Client::DEFAULT_RETRY_DELAY` | `1.0` | Delay before the first retry (seconds) |

## Timeouts and custom transports

```ruby
client = BrickTrack::Client.new(timeout: 60) # seconds, default 120
client.search_sets(query: "millennium falcon", request_options: { timeout: 30 })
```

A transport is any object with `call(method:, url:, headers:, body:, timeout:)` returning `[status, headers, body]`; the default is `BrickTrack::NetHTTPTransport`.

## Endpoints

9 methods, generated from the [OpenAPI document](https://www.bricktrack.dev/openapi.json).

| Method | HTTP | Description |
| --- | --- | --- |
| `check_product` | POST `/products/{id}/check` | Asks for a check right away (1 credit), at most once per 5 minutes; earlier calls return the product unchanged. A paused product has to be… |
| `clear_target_price` | PATCH `/products/{id}` | Removes the target price: sends `{"target_price": null}`, which `update_product` cannot since `nil` values are omitted. |
| `delete_product` | DELETE `/products/{id}` | Removes the product and its price history. |
| `get_account` | GET `/account` | Your plan, the credits left (monthly allowance and packs), how many products you track and the credits they use per month, the credits each… |
| `get_product` | GET `/products/{id}` | The product's latest state and every price read of the period, oldest first. The history covers every read of this set number on this marke… |
| `get_set_history` | GET `/history` | Every price BrickTrack read for a set number on a marketplace over the period, whoever tracks it, oldest first, with the lowest, highest an… |
| `list_products` | GET `/products` | Your watchlist, newest first, with each product's latest state and its recent prices (trend). Filter with set_number (and marketplace) to k… |
| `search_sets` | GET `/search` | LEGO sets matching a name, a theme or the start of a set number (up to 20, the biggest first), from BrickTrack's catalog of official sets,… |
| `track_product` | POST `/products` | Adds a set number or a LEGO link to your watchlist. The first check runs in the background within seconds (checking is true until then): po… |
| `update_product` | PATCH `/products/{id}` | Target price, drop alerts, check interval, or pause. Send only what changes. On the free plan, alerts (price drop, back in stock, target pr… |

## All BrickTrack SDKs

| SDK | Package | Install |
| --- | --- | --- |
| Node.js | [`@bricktrack/sdk`](https://www.npmjs.com/package/@bricktrack/sdk) | `npm install @bricktrack/sdk` |
| Python | [`bricktrack`](https://pypi.org/project/bricktrack/) | `pip install bricktrack` |
| Go | [`bricktrack-go`](https://pkg.go.dev/github.com/bricktrackdev/bricktrack-go) | `go get github.com/bricktrackdev/bricktrack-go` |
| .NET | [`BrickTrack`](https://www.nuget.org/packages/BrickTrack) | `dotnet add package BrickTrack` |
| Ruby | [`bricktrack`](https://rubygems.org/gems/bricktrack) | `gem install bricktrack` |
| PHP | [`bricktrack/sdk`](https://packagist.org/packages/bricktrack/sdk) | `composer require bricktrack/sdk` |
| Java | [`bricktrack-java`](https://github.com/bricktrackdev/bricktrack-java) | build from source, see its README |
| CLI | [`@bricktrack/cli`](https://www.npmjs.com/package/@bricktrack/cli) | `npm install -g @bricktrack/cli` |
| MCP server | [`@bricktrack/mcp`](https://www.npmjs.com/package/@bricktrack/mcp) | `npx -y @bricktrack/mcp` |

## Trademarks

LEGO® is a trademark of the LEGO Group of companies which does not sponsor, authorize or endorse this software.

## License

MIT — see [LICENSE](LICENSE).
