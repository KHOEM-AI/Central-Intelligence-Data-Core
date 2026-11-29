"use strict";

class ValidationError extends Error {}

function validate(input) {
  if (input === null || typeof input !== "object" || Array.isArray(input)) {
    throw new ValidationError("body must be a JSON object");
  }
  const title = typeof input.title === "string" ? input.title.trim() : "";
  if (title.length < 1 || title.length > 100) {
    throw new ValidationError("title must be 1-100 characters");
  }
  const body = input.body === undefined ? "" : input.body;
  if (typeof body !== "string" || body.length > 1000) {
    throw new ValidationError("body must be a string of at most 1000 characters");
  }
  return { title, body };
}

/** In-memory store. Swap it for a database in a real service. */
class NoteStore {
  #notes = new Map();
  #next = 1;

  list() {
    return [...this.#notes.values()];
  }

  get(id) {
    return this.#notes.get(id);
  }

  create(input) {
    const { title, body } = validate(input);
    const note = { id: this.#next++, title, body };
    this.#notes.set(note.id, note);
    return note;
  }

  delete(id) {
    return this.#notes.delete(id);
  }
}

module.exports = { NoteStore, ValidationError };
