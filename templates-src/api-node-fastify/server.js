const fastify = require("fastify");

function build() {
  const app = fastify();
  app.get("/health", async () => ({ ok: true }));
  return app;
}

if (require.main === module) {
  build().listen({ port: 3000, host: "127.0.0.1" }).then(() => console.log("http://127.0.0.1:3000"));
}

module.exports = { build };
