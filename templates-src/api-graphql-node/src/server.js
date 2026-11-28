"use strict";
const { createServer } = require("node:http");
const { createSchema, createYoga } = require("graphql-yoga");
const { typeDefs, resolvers } = require("./schema");

const PORT = Number(process.env.PORT) || 4000;
const yoga = createYoga({ schema: createSchema({ typeDefs, resolvers }) });

createServer(yoga).listen(PORT, () => {
  console.log(`__NAME__ GraphQL on http://localhost:${PORT}/graphql`);
});
