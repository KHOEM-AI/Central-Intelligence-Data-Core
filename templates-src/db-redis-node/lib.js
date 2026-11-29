"use strict";

const { createClient } = require("redis");

/** Connects once and fails fast (no endless reconnect loop) if Redis is down. */
async function connect(url = process.env.REDIS_URL || "redis://127.0.0.1:6379") {
  const client = createClient({ url, socket: { reconnectStrategy: false } });
  client.on("error", () => {});
  await client.connect();
  return client;
}

// INCR + EXPIRE must be atomic, otherwise a crash between them leaves a counter
// that never expires. A Lua script runs as a single step on the server.
const RATE_SCRIPT = `
local count = redis.call('INCR', KEYS[1])
if count == 1 then redis.call('EXPIRE', KEYS[1], ARGV[1]) end
return { count, redis.call('TTL', KEYS[1]) }
`;

/** Fixed-window rate limiter: at most `limit` calls per `windowSec` per key. */
async function rateLimit(client, key, limit, windowSec) {
  if (!Number.isInteger(limit) || limit < 1) throw new RangeError("limit must be a positive integer");
  if (!Number.isInteger(windowSec) || windowSec < 1) throw new RangeError("windowSec must be a positive integer");
  const [count, ttl] = await client.eval(RATE_SCRIPT, {
    keys: [`rl:${key}`],
    arguments: [String(windowSec)],
  });
  return { allowed: count <= limit, remaining: Math.max(0, limit - count), resetIn: ttl };
}

/** Read-through cache: return the cached JSON value or call `loader` and store its result. */
async function cached(client, key, ttlSec, loader) {
  const hit = await client.get(`cache:${key}`);
  if (hit !== null) return { value: JSON.parse(hit), hit: true };
  const value = await loader();
  await client.set(`cache:${key}`, JSON.stringify(value), { EX: ttlSec });
  return { value, hit: false };
}

module.exports = { connect, rateLimit, cached };
