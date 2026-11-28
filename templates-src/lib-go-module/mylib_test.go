package mylib

import "testing"

func TestGreet(t *testing.T) {
	if got := Greet("A"); got != "Hello, A" {
		t.Fatalf("got %q", got)
	}
}
