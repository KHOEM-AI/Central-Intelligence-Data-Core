# Notes API (Node.js + Fastify)

A small REST API with input validation, JSON errors and tests.
Requires Node.js 20 or newer.

    npm install
    node server.js                # http://127.0.0.1:3000  (PORT / HOST env vars)
    node --test                   # run the tests

| Method | Path | Result |
|---|---|---|
| GET | `/health` | `200 {"ok":true}` |
| GET | `/notes` | `200` list of notes |
| POST | `/notes` | `201` note, or `400` if invalid |
| GET | `/notes/:id` | `200` note, or `404` |
| DELETE | `/notes/:id` | `204`, or `404` |

Example:

    curl -s -X POST localhost:3000/notes -H 'content-type: application/json' \
      -d '{"title":"hello","body":"world"}'

Layout: `store.js` holds the validation and the in-memory store (testable without
Fastify); `server.js` wires the routes and error handling. The store is in memory,
so data is lost on restart: replace `NoteStore` with a database for real use.
