// wcl: count lines, words and bytes (a small `wc`).
#include <cctype>
#include <fstream>
#include <iostream>
#include <string>

static void usage(std::ostream& out) {
    out << "usage: wcl [-l] [-w] [-c] [FILE]\n"
           "  -l  count lines\n"
           "  -w  count words\n"
           "  -c  count bytes\n"
           "  -h  show this help\n"
           "With no option all three counts are printed.\n"
           "FILE defaults to standard input (\"-\" also means standard input).\n";
}

struct Counts {
    unsigned long lines = 0, words = 0, bytes = 0;
};

static Counts count(std::istream& in) {
    Counts c;
    bool in_word = false;
    char ch;
    while (in.get(ch)) {
        c.bytes++;
        if (ch == '\n') c.lines++;
        if (std::isspace(static_cast<unsigned char>(ch))) {
            in_word = false;
        } else if (!in_word) {
            in_word = true;
            c.words++;
        }
    }
    return c;
}

int main(int argc, char** argv) {
    bool want_l = false, want_w = false, want_c = false;
    std::string path;
    bool have_path = false;

    for (int i = 1; i < argc; i++) {
        std::string a = argv[i];
        if (a == "-h" || a == "--help") {
            usage(std::cout);
            return 0;
        } else if (a == "-l") {
            want_l = true;
        } else if (a == "-w") {
            want_w = true;
        } else if (a == "-c") {
            want_c = true;
        } else if (a.size() > 1 && a[0] == '-') {
            std::cerr << "error: unknown option " << a << "\n";
            usage(std::cerr);
            return 2;
        } else if (have_path) {
            std::cerr << "error: too many arguments\n";
            usage(std::cerr);
            return 2;
        } else {
            path = a;
            have_path = true;
        }
    }
    if (!want_l && !want_w && !want_c) want_l = want_w = want_c = true;

    const bool use_stdin = !have_path || path == "-";
    Counts c;
    if (use_stdin) {
        c = count(std::cin);
    } else {
        std::ifstream file(path, std::ios::binary);
        if (!file) {
            std::cerr << "error: cannot read " << path << "\n";
            return 1;
        }
        c = count(file);
    }

    std::string sep;
    if (want_l) { std::cout << sep << c.lines; sep = " "; }
    if (want_w) { std::cout << sep << c.words; sep = " "; }
    if (want_c) { std::cout << sep << c.bytes; }
    if (!use_stdin) std::cout << " " << path;
    std::cout << "\n";
    return 0;
}
