/* wcl: count lines, words and bytes (a small `wc`). */
#include <ctype.h>
#include <stdio.h>
#include <string.h>

static void usage(FILE *out) {
    fputs("usage: wcl [-l] [-w] [-c] [FILE]\n"
          "  -l  count lines\n"
          "  -w  count words\n"
          "  -c  count bytes\n"
          "  -h  show this help\n"
          "With no option all three counts are printed.\n"
          "FILE defaults to standard input (\"-\" also means standard input).\n",
          out);
}

int main(int argc, char **argv) {
    int want_l = 0, want_w = 0, want_c = 0;
    const char *path = NULL;

    for (int i = 1; i < argc; i++) {
        const char *a = argv[i];
        if (strcmp(a, "-h") == 0 || strcmp(a, "--help") == 0) {
            usage(stdout);
            return 0;
        } else if (strcmp(a, "-l") == 0) {
            want_l = 1;
        } else if (strcmp(a, "-w") == 0) {
            want_w = 1;
        } else if (strcmp(a, "-c") == 0) {
            want_c = 1;
        } else if (a[0] == '-' && a[1] != '\0') {
            fprintf(stderr, "error: unknown option %s\n", a);
            usage(stderr);
            return 2;
        } else if (path != NULL) {
            fputs("error: too many arguments\n", stderr);
            usage(stderr);
            return 2;
        } else {
            path = a;
        }
    }
    if (!want_l && !want_w && !want_c) want_l = want_w = want_c = 1;

    int use_stdin = (path == NULL || strcmp(path, "-") == 0);
    FILE *in = use_stdin ? stdin : fopen(path, "rb");
    if (in == NULL) {
        fprintf(stderr, "error: cannot read %s\n", path);
        return 1;
    }

    unsigned long lines = 0, words = 0, bytes = 0;
    int in_word = 0, ch;
    while ((ch = getc(in)) != EOF) {
        bytes++;
        if (ch == '\n') lines++;
        if (isspace((unsigned char)ch)) {
            in_word = 0;
        } else if (!in_word) {
            in_word = 1;
            words++;
        }
    }
    int read_failed = ferror(in);
    if (!use_stdin) fclose(in);
    if (read_failed) {
        fputs("error: read failed\n", stderr);
        return 1;
    }

    const char *sep = "";
    if (want_l) { printf("%s%lu", sep, lines); sep = " "; }
    if (want_w) { printf("%s%lu", sep, words); sep = " "; }
    if (want_c) { printf("%s%lu", sep, bytes); }
    if (!use_stdin) printf(" %s", path);
    putchar('\n');
    return 0;
}
