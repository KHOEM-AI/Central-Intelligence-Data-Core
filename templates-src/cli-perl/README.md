# wcl (Perl)

A small `wc` clone: counts lines, words and bytes from a file or standard input.
Uses only core Perl, no modules to install.

    perl wcl.pl README.md
    printf 'a b\n' | perl wcl.pl -w
    RUN="perl wcl.pl" bash test.sh     # run the behaviour tests

Options: `-l` lines, `-w` words, `-c` bytes, `-h` help (no option = all three).

Exit codes: `0` ok, `1` I/O error (e.g. file not found), `2` bad usage.
Errors go to stderr, results to stdout.
