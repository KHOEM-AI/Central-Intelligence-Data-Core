# wcl (Ruby)

A small `wc` clone: counts lines, words and bytes from a file or standard input.

    ruby wcl.rb README.md
    RUN="ruby wcl.rb" bash test.sh

Options: `-l` lines, `-w` words, `-c` bytes, `-h` help (no option = all three).

Exit codes: `0` ok, `1` I/O error (e.g. file not found), `2` bad usage.
Errors go to stderr, results to stdout.

`test.sh` is language-independent: set `RUN` to the command to test.
