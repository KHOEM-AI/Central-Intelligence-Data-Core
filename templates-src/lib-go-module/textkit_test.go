package textkit

import (
	"strings"
	"testing"
)

func TestSlugify(t *testing.T) {
	cases := []struct{ in, want string }{
		{"Hello, World!", "hello-world"},
		{"  Multiple   spaces  ", "multiple-spaces"},
		{"Café au lait", "café-au-lait"},
		{"a_b-c", "a-b-c"},
		{"Go 1.21 released", "go-1-21-released"},
		{"---", ""},
		{"", ""},
		{"ខ្មែរ ភាសា", "ខ្មែរ-ភាសា"},
	}
	for _, c := range cases {
		if got := Slugify(c.in); got != c.want {
			t.Errorf("Slugify(%q) = %q, want %q", c.in, got, c.want)
		}
	}
}

func TestTruncate(t *testing.T) {
	cases := []struct {
		in    string
		limit int
		want  string
	}{
		{"hello", 10, "hello"},
		{"hello", 5, "hello"},
		{"hello world", 5, "hell…"},
		{"héllo wörld", 6, "héllo…"},
		{"abc", 1, "…"},
		{"abc", 0, ""},
		{"abc", -3, ""},
		{"", 5, ""},
	}
	for _, c := range cases {
		if got := Truncate(c.in, c.limit); got != c.want {
			t.Errorf("Truncate(%q, %d) = %q, want %q", c.in, c.limit, got, c.want)
		}
	}
}

func TestWordCount(t *testing.T) {
	cases := []struct {
		in   string
		want int
	}{
		{"", 0},
		{"one", 1},
		{"  a  b\tc\n", 3},
	}
	for _, c := range cases {
		if got := WordCount(c.in); got != c.want {
			t.Errorf("WordCount(%q) = %d, want %d", c.in, got, c.want)
		}
	}
}

// Whatever the input, a slug has no leading, trailing or doubled dashes.
// `go test` runs the seed corpus; `go test -fuzz=FuzzSlugify` explores further.
func FuzzSlugify(f *testing.F) {
	for _, seed := range []string{"", "a", "--a--", "Hello, World!", "ខ្មែរ ភាសា", "a  b", "\xff\xfe"} {
		f.Add(seed)
	}
	f.Fuzz(func(t *testing.T, s string) {
		got := Slugify(s)
		if strings.HasPrefix(got, "-") || strings.HasSuffix(got, "-") || strings.Contains(got, "--") {
			t.Fatalf("Slugify(%q) = %q has a bad dash", s, got)
		}
	})
}
