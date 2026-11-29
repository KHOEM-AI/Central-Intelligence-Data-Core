"use strict";

const fastify = require("fastify");
const { NoteStore, ValidationError } = require("./store");

function buildApp({ store = new NoteStore(), logger = false } = {}) {
  const app = fastify({ logger });

  app.get("/health", async () => ({ ok: true }));

  app.get("/notes", async () => store.list());

  app.post("/notes", async (req, reply) => {
    const note = store.create(req.body);
    return reply.code(201).send(note);
  });

  app.get("/notes/:id", async (req, reply) => {
    const note = store.get(Number(req.params.id));
    if (!note) return reply.code(404).send({ error: "note not found" });
    return note;
  });

  app.delete("/notes/:id", async (req, reply) => {
    if (!store.delete(Number(req.params.id))) {
      return reply.code(404).send({ error: "note not found" });
    }
    return reply.code(204).send();
  });

  app.setNotFoundHandler((req, reply) => reply.code(404).send({ error: "route not found" }));

  app.setErrorHandler((err, req, reply) => {
    if (err instanceof ValidationError) {
      return reply.code(400).send({ error: err.message });
    }
    if (err.statusCode && err.statusCode < 500) {
      return reply.code(err.statusCode).send({ error: err.message });
    }
    req.log.error(err);
    return reply.code(500).send({ error: "internal error" });
  });

  return app;
}

module.exports = { buildApp };

if (require.main === module) {
  const port = Number(process.env.PORT) || 3000;
  const host = process.env.HOST || "127.0.0.1";
  const app = buildApp({ logger: true });
  for (const sig of ["SIGINT", "SIGTERM"]) {
    process.on(sig, () => app.close().then(() => process.exit(0)));
  }
  app.listen({ port, host }).catch((err) => {
    console.error(err);
    process.exit(1);
  });
}
