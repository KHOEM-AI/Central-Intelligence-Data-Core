package main

import (
	"sort"
	"strings"
	"sync"
)

// Note is the resource served by the API.
type Note struct {
	ID    int    `json:"id"`
	Title string `json:"title"`
	Body  string `json:"body"`
}

// NoteInput is the request body for creating a note.
type NoteInput struct {
	Title string `json:"title"`
	Body  string `json:"body"`
}

// ValidationError is returned for bad client input (HTTP 400).
type ValidationError struct{ Msg string }

func (e *ValidationError) Error() string { return e.Msg }

func (in NoteInput) validate() (NoteInput, error) {
	title := strings.TrimSpace(in.Title)
	if n := len([]rune(title)); n < 1 || n > 100 {
		return in, &ValidationError{"title must be 1-100 characters"}
	}
	if len([]rune(in.Body)) > 1000 {
		return in, &ValidationError{"body must be at most 1000 characters"}
	}
	return NoteInput{Title: title, Body: in.Body}, nil
}

// Store is an in-memory, concurrency-safe note store.
// Replace it with a database-backed implementation for real use.
type Store struct {
	mu    sync.Mutex
	notes map[int]Note
	next  int
}

func NewStore() *Store { return &Store{notes: map[int]Note{}, next: 1} }

func (s *Store) Create(in NoteInput) (Note, error) {
	clean, err := in.validate()
	if err != nil {
		return Note{}, err
	}
	s.mu.Lock()
	defer s.mu.Unlock()
	n := Note{ID: s.next, Title: clean.Title, Body: clean.Body}
	s.next++
	s.notes[n.ID] = n
	return n, nil
}

func (s *Store) List() []Note {
	s.mu.Lock()
	defer s.mu.Unlock()
	out := make([]Note, 0, len(s.notes))
	for _, n := range s.notes {
		out = append(out, n)
	}
	sort.Slice(out, func(i, j int) bool { return out[i].ID < out[j].ID })
	return out
}

func (s *Store) Get(id int) (Note, bool) {
	s.mu.Lock()
	defer s.mu.Unlock()
	n, ok := s.notes[id]
	return n, ok
}

func (s *Store) Delete(id int) bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	_, ok := s.notes[id]
	delete(s.notes, id)
	return ok
}
