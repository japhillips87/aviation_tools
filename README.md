# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...

## Airports API

- `GET /airports`: public, lists ICAOs.
- `POST /airports`: requires the `AIRPORTS_TOKEN` env var to be set on the server, and the same value sent by the client:

      curl -X POST "https://HOST/airports?token=YOURTOKEN" -d "airport[icao]=KJFK"
      curl -X POST https://HOST/airports -H "X-Token: YOURTOKEN" -d "airport[icao]=KJFK"

  Prefer the header form: query strings can end up in logs. Pick a token you can type but not guess (e.g. 4 random words). Without `AIRPORTS_TOKEN` set (or if it is under 12 characters), all writes are rejected.
- ICAOs are upcased and must be 3-4 letters/digits.
- Rate limits (rack-attack, per connection peer): `/metars` 30/min, `GET /airports` 60/min, `POST /airports` 10/min, 60 writes/hour overall.
