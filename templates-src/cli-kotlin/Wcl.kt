import java.io.File
import java.io.FileInputStream
import java.io.IOException
import java.io.InputStream
import kotlin.system.exitProcess

private const val USAGE = "usage: wcl [-l] [-w] [-c] [FILE]\n" +
    "  -l  count lines\n" +
    "  -w  count words\n" +
    "  -c  count bytes\n" +
    "  -h  show this help\n" +
    "With no option all three counts are printed.\n" +
    "FILE defaults to standard input (\"-\" also means standard input).\n"

/** Returns [lines, words, bytes]. */
fun count(input: InputStream): LongArray {
    var lines = 0L
    var words = 0L
    var bytes = 0L
    var inWord = false
    val buf = ByteArray(65536)
    while (true) {
        val n = input.read(buf)
        if (n < 0) break
        bytes += n
        for (i in 0 until n) {
            val b = buf[i].toInt() and 0xff
            if (b == 10) lines++
            if (b == 32 || b in 9..13) {
                inWord = false
            } else if (!inWord) {
                inWord = true
                words++
            }
        }
    }
    return longArrayOf(lines, words, bytes)
}

/** Runs the tool and returns the exit code (0 ok, 1 I/O error, 2 bad usage). */
fun run(args: Array<String>): Int {
    var wantL = false
    var wantW = false
    var wantC = false
    var path: String? = null
    for (a in args) {
        when {
            a == "-h" || a == "--help" -> {
                print(USAGE)
                return 0
            }
            a == "-l" -> wantL = true
            a == "-w" -> wantW = true
            a == "-c" -> wantC = true
            a.length > 1 && a[0] == '-' -> {
                System.err.println("error: unknown option $a")
                System.err.print(USAGE)
                return 2
            }
            path != null -> {
                System.err.println("error: too many arguments")
                System.err.print(USAGE)
                return 2
            }
            else -> path = a
        }
    }
    if (!wantL && !wantW && !wantC) {
        wantL = true
        wantW = true
        wantC = true
    }

    val p = path
    val useStdin = p == null || p == "-"
    val c: LongArray = try {
        if (useStdin) {
            count(System.`in`)
        } else {
            val f = File(p!!)
            if (f.isDirectory) throw IOException("is a directory")
            FileInputStream(f).use { count(it) }
        }
    } catch (e: IOException) {
        System.err.println("error: cannot read " + (if (useStdin) "standard input" else p))
        return 1
    }

    val parts = mutableListOf<String>()
    if (wantL) parts.add(c[0].toString())
    if (wantW) parts.add(c[1].toString())
    if (wantC) parts.add(c[2].toString())
    if (!useStdin) parts.add(p!!)
    println(parts.joinToString(" "))
    return 0
}

fun main(args: Array<String>) {
    val code = run(args)
    System.out.flush()
    exitProcess(code)
}
