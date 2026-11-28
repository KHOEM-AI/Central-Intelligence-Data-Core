"use strict";
const express = require("express");

const PORT = Number(process.env.PORT) || 3000;
const app = express();

app.disable("x-powered-by");
app.use(express.json({ limit: "100kb" }));

app.get("/health", (_req, res) => res.json({ status: "ok" }));

app.get("/api/hello", (req, res) => {
  res.json({ message: `Hello, ${req.query.name || "world"}!` });
});

app.use((_req, res) => res.status(404).json({ error: "not_found" }));

app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(500).json({ error: "server_error" });
});

if (require.main === module) {
  app.listen(PORT, () => console.log(`__NAME__ listening on :${PORT}`));
}

module.exports = app;
