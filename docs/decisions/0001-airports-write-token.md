# 0001: Shared-secret token for POST /airports, plus validation and throttling

**Size:** small (one controller concern, one model validation, one initializer)

## Context
`POST /airports` was open to anyone, accepted any string as an ICAO, and nothing limited request rates.

## Decision
- `POST /airports` requires a token matching the `AIRPORTS_TOKEN` env var, sent as `?token=...` or an `X-Token` header. If the env var is unset or shorter than 12 characters, all writes are rejected (fail closed).
- ICAO is upcased/stripped and must match `/\A[A-Z0-9]{3,4}\z/`.
- `rack-attack` throttles per connection peer (`REMOTE_ADDR`, not the spoofable `X-Forwarded-For`): `/metars` 30/min, `GET /airports` 60/min, `POST /airports` 10/min, plus a global cap of 60 writes/hour.
- Routes use `format: false` so `/airports.json` and `/metars.json` don't exist (a security review found they bypassed the throttles).

## Alternatives
- Rails `http_token_authenticate_or` / `Authorization: Bearer`: more standard but harder to type; the owner wanted something simple. The header form is still available.
- Per-user accounts/API keys in the DB: overkill for a single-owner tool.
- Reverse-proxy-level auth on the NAS: good extra layer, but not under this repo's control.

## Justification
A single constant-time-compared secret is the least friction for a one-owner API. Query-param tokens can land in access logs; `token` is already in Rails' `filter_parameters`, and the header form avoids it entirely. Throttling follows OWASP API4 (unrestricted resource consumption).

## How to reverse it
Remove `before_action :require_token!` from `app/controllers/airports_controller.rb`; delete `config/initializers/rack_attack.rb` and the `rack-attack` gem; relax the format validation in `app/models/airport.rb`.

## Notes
Throttling keys on the socket peer. Behind a reverse proxy or Docker bridge that is the proxy's address, so all clients share one bucket; acceptable for a single-owner app. Throttle state is in-process memory and resets on container restart.
