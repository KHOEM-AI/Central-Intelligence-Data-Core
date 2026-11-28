const { createClient } = require("redis");

async function demo(url = "redis://127.0.0.1:6379") {
  const c = createClient({ url, socket: { reconnectStrategy: false } });
  c.on("error", () => {});
  await c.connect();
  try {
    await c.set("greeting", "Hello, KHOEM");
    const greeting = await c.get("greeting");
    const counter = await c.incr("counter");
    return { greeting, counter };
  } finally {
    await c.quit();
  }
}

module.exports = { demo };

if (require.main === module) {
  demo(process.env.REDIS_URL).then(console.log);
}
