"use strict";

const { connect, rateLimit, cached } = require("./lib");

async function main() {
  const client = await connect();
  try {
    for (let i = 1; i <= 5; i++) {
      const r = await rateLimit(client, "demo-user", 3, 10);
      console.log(`request ${i}: ${r.allowed ? "allowed" : "blocked"} (remaining ${r.remaining}, resets in ${r.resetIn}s)`);
    }
    for (let i = 1; i <= 2; i++) {
      const r = await cached(client, "greeting", 30, async () => ({ text: "Hello, KHOEM" }));
      console.log(`cache ${i}: ${r.hit ? "hit" : "miss"} ->`, r.value);
    }
  } finally {
    await client.quit();
  }
}

main().catch((err) => {
  console.error("error:", err.message);
  process.exit(1);
});
