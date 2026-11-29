package main

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func do(h http.Handler, method, path, body string) *httptest.ResponseRecorder {
	var req *http.Request
	if body == "" {
		req = httptest.NewRequest(method, path, nil)
	} else {
		req = httptest.NewRequest(method, path, strings.NewReader(body))
		req.Header.Set("Content-Type", "application/json")
	}
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	return rec
}

func TestHealth(t *testing.T) {
	rec := do(NewRouter(NewStore()), "GET", "/health", "")
	if rec.Code != http.StatusOK || !strings.Contains(rec.Body.String(), `"ok":true`) {
		t.Fatalf("got %d %s", rec.Code, rec.Body.String())
	}
}

func TestCreateGetListDelete(t *testing.T) {
	h := NewRouter(NewStore())

	rec := do(h, "POST", "/notes", `{"title":"  hello ","body":"world"}`)
	if rec.Code != http.StatusCreated {
		t.Fatalf("create: got %d %s", rec.Code, rec.Body.String())
	}
	var n Note
	if err := json.Unmarshal(rec.Body.Bytes(), &n); err != nil {
		t.Fatal(err)
	}
	if n.ID != 1 || n.Title != "hello" || n.Body != "world" {
		t.Fatalf("unexpected note %+v", n)
	}

	if rec = do(h, "GET", "/notes/1", ""); rec.Code != http.StatusOK {
		t.Fatalf("get: got %d", rec.Code)
	}

	rec = do(h, "GET", "/notes", "")
	var notes []Note
	if err := json.Unmarshal(rec.Body.Bytes(), &notes); err != nil || len(notes) != 1 {
		t.Fatalf("list: %v %s", err, rec.Body.String())
	}

	if rec = do(h, "DELETE", "/notes/1", ""); rec.Code != http.StatusNoContent {
		t.Fatalf("delete: got %d", rec.Code)
	}
	if rec = do(h, "GET", "/notes/1", ""); rec.Code != http.StatusNotFound {
		t.Fatalf("get after delete: got %d", rec.Code)
	}
}

func TestEmptyListIsJSONArray(t *testing.T) {
	rec := do(NewRouter(NewStore()), "GET", "/notes", "")
	if strings.TrimSpace(rec.Body.String()) != "[]" {
		t.Fatalf("got %q", rec.Body.String())
	}
}

func TestValidationErrors(t *testing.T) {
	h := NewRouter(NewStore())
	bad := []string{
		`{}`,
		`{"title":""}`,
		`{"title":"   "}`,
		`{"title":"x","body":123}`,
		`{"title":"x","extra":1}`,
		`not json`,
		`{"title":"` + strings.Repeat("x", 101) + `"}`,
	}
	for _, body := range bad {
		rec := do(h, "POST", "/notes", body)
		if rec.Code != http.StatusBadRequest {
			t.Errorf("body %.30q: got %d, want 400", body, rec.Code)
		}
		if !strings.Contains(rec.Body.String(), `"error"`) {
			t.Errorf("body %.30q: no error field in %s", body, rec.Body.String())
		}
	}
}

func TestNotFoundAndMethodNotAllowed(t *testing.T) {
	h := NewRouter(NewStore())
	for _, c := range []struct {
		method, path string
		want         int
	}{
		{"GET", "/nope", 404},
		{"GET", "/notes/abc", 404},
		{"GET", "/notes/99", 404},
		{"DELETE", "/notes/99", 404},
		{"PUT", "/notes", 405},
	} {
		if rec := do(h, c.method, c.path, ""); rec.Code != c.want {
			t.Errorf("%s %s: got %d, want %d", c.method, c.path, rec.Code, c.want)
		}
	}
}
