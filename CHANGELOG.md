# Changelog

## Unreleased
- Fix `/metars` 500: aviationweather.gov rejects fractional `hours`; use `hours=3` and keep the newest observation per station.
- `POST /airports` now requires `AIRPORTS_TOKEN` (query `token` or `X-Token` header).
- ICAO format validation and normalization.
- Per-IP rate limiting via `rack-attack` (new dependency).
- Fix spec helper for Rails 8 (`fixture_paths`).
