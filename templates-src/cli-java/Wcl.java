import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.PrintStream;

/** wcl: count lines, words and bytes (a small wc). */
public class Wcl {
    private static final String USAGE =
        "usage: wcl [-l] [-w] [-c] [FILE]\n"
        + "  -l  count lines\n"
        + "  -w  count words\n"
        + "  -c  count bytes\n"
        + "  -h  show this help\n"
        + "With no option all three counts are printed.\n"
        + "FILE defaults to standard input (\"-\" also means standard input).\n";

    static long[] count(InputStream in) throws IOException {
        long lines = 0, words = 0, bytes = 0;
        boolean inWord = false;
        byte[] buf = new byte[65536];
        int n;
        while ((n = in.read(buf)) != -1) {
            bytes += n;
            for (int i = 0; i < n; i++) {
                int b = buf[i] & 0xff;
                if (b == '\n') lines++;
                if (b == ' ' || (b >= 9 && b <= 13)) {
                    inWord = false;
                } else if (!inWord) {
                    inWord = true;
                    words++;
                }
            }
        }
        return new long[] {lines, words, bytes};
    }

    /** Runs the tool and returns the process exit code (0 ok, 1 I/O error, 2 bad usage). */
    static int run(String[] args, InputStream stdin, PrintStream out, PrintStream err) {
        boolean wantL = false, wantW = false, wantC = false;
        String path = null;
        for (String a : args) {
            if (a.equals("-h") || a.equals("--help")) {
                out.print(USAGE);
                return 0;
            } else if (a.equals("-l")) {
                wantL = true;
            } else if (a.equals("-w")) {
                wantW = true;
            } else if (a.equals("-c")) {
                wantC = true;
            } else if (a.length() > 1 && a.charAt(0) == '-') {
                err.println("error: unknown option " + a);
                err.print(USAGE);
                return 2;
            } else if (path != null) {
                err.println("error: too many arguments");
                err.print(USAGE);
                return 2;
            } else {
                path = a;
            }
        }
        if (!wantL && !wantW && !wantC) {
            wantL = true;
            wantW = true;
            wantC = true;
        }

        boolean useStdin = path == null || path.equals("-");
        long[] c;
        try {
            if (useStdin) {
                c = count(stdin);
            } else if (new File(path).isDirectory()) {
                throw new IOException("is a directory");
            } else {
                try (InputStream in = new FileInputStream(path)) {
                    c = count(in);
                }
            }
        } catch (IOException e) {
            err.println("error: cannot read " + (useStdin ? "standard input" : path));
            return 1;
        }

        StringBuilder sb = new StringBuilder();
        if (wantL) sb.append(c[0]);
        if (wantW) sb.append(sb.length() > 0 ? " " : "").append(c[1]);
        if (wantC) sb.append(sb.length() > 0 ? " " : "").append(c[2]);
        if (!useStdin) sb.append(' ').append(path);
        out.println(sb);
        return 0;
    }

    public static void main(String[] args) {
        int code = run(args, System.in, System.out, System.err);
        System.out.flush();
        System.exit(code);
    }
}
