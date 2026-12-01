# wcl (Elixir)

A small `wc` clone: counts lines, words and bytes from a file or standard input.
Built as an escript (a single runnable file; needs Erlang/Elixir installed).

    make                  # builds ./wcl
    ./wcl README.md
    printf 'a b\n' | ./wcl -w
    make test             # ExUnit tests + the shared behaviour tests

Options: `-l` lines, `-w` words, `-c` bytes, `-h` help (no option = all three).

Exit codes: `0` ok, `1` I/O error (e.g. file not found), `2` bad usage.
Errors go to stderr, results to stdout.

`MIX_OS_CONCURRENCY_LOCK=0` in the Makefile works around Android/Termux, which
does not support the hard links Mix uses for its compile lock. It is harmless
elsewhere.
