package main

import "testing"

func TestGreet(t *testing.T) {
	if Greet("A") != "Hello, A" {
		t.Fatal("bad greeting")
	}
}
