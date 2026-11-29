# Redis patterns (Node.js)

Two patterns you actually use with Redis, with tests: a **fixed-window rate
limiter** and a **read-through cache**. Uses `node-redis` v4.

    npm install
    node app.js                   # demo (needs a Redis on localhost:6379)
    node --test                   # starts a throwaway redis-server on port 16380

The tests need `redis-server` (Termux: `pkg install redis`); without it they are
skipped, not failed, so a skipped run proves nothing: check the output.

`rateLimit(client, key, limit, windowSec)` returns `{allowed, remaining, resetIn}`.
The counter increment and its expiry run in one Lua script so a crash can never
leave a counter without a TTL. `cached(client, key, ttlSec, loader)` returns
`{value, hit}` and stores the loader result as JSON with an expiry.

Set `REDIS_URL` to connect elsewhere. The client does not auto-reconnect: add a
reconnect strategy for long-running services.
