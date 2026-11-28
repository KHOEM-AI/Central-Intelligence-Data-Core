"use strict";

const typeDefs = /* GraphQL */ `
  type Query {
    hello(name: String = "world"): String!
    health: String!
  }
`;

const resolvers = {
  Query: {
    hello: (_parent, { name }) => `Hello, ${name}!`,
    health: () => "ok",
  },
};

module.exports = { typeDefs, resolvers };
