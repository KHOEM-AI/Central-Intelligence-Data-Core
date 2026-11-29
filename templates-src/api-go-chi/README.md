# Notes API (Go + chi)

A small REST API with input validation, JSON errors, graceful shutdown and tests.

    go mod tidy               # fetches chi and writes go.sum
    go run .                  # http://127.0.0.1:8080   (ADDR env var to change)
    go test ./...

| Method | Path | Result |
|---|---|---|
| GET | `/health` | `200 {"ok":true}` |
| GET | `/notes` | `200` list of notes (always a JSON array) |
| POST | `/notes` | `201` note, or `400` if invalid / unknown fields |
| GET | `/notes/{id}` | `200` note, or `404` |
| DELETE | `/notes/{id}` | `204`, or `404` |

Unknown routes return `404` and wrong methods `405`, both as `{"error": "..."}`.

Layout: `store.go` (types, validation, in-memory store), `server.go` (routes),
`main.go` (process setup). The store is in memory, so data is lost on restart:
implement the same methods on top of a database for real use.
