## wcl: count lines, words and bytes (a small wc).
import std/[os, strutils]

const usage = """usage: wcl [-l] [-w] [-c] [FILE]
  -l  count lines
  -w  count words
  -c  count bytes
  -h  show this help
With no option all three counts are printed.
FILE defaults to standard input ("-" also means standard input).
"""

proc usageError(msg: string) =
  stderr.writeLine("error: " & msg)
  stderr.write(usage)
  quit(2)

proc ioError(what: string) =
  stderr.writeLine("error: cannot read " & what)
  quit(1)

proc count(f: File): tuple[lines, words, bytes: int] =
  var buf: array[65536, char]
  var inWord = false
  while true:
    let n = f.readBuffer(addr buf[0], buf.len)
    if n <= 0: break
    result.bytes += n
    for i in 0 ..< n:
      let b = ord(buf[i])
      if b == 10: inc result.lines
      if b == 32 or (b >= 9 and b <= 13):
        inWord = false
      elif not inWord:
        inWord = true
        inc result.words

var wantL, wantW, wantC = false
var path = ""
var havePath = false
for a in commandLineParams():
  if a == "-h" or a == "--help":
    stdout.write(usage)
    quit(0)
  elif a == "-l": wantL = true
  elif a == "-w": wantW = true
  elif a == "-c": wantC = true
  elif a.len > 1 and a[0] == '-':
    usageError("unknown option " & a)
  elif havePath:
    usageError("too many arguments")
  else:
    path = a
    havePath = true
if not (wantL or wantW or wantC):
  wantL = true
  wantW = true
  wantC = true

let useStdin = (not havePath) or path == "-"
var f: File
if useStdin:
  f = stdin
elif dirExists(path) or not open(f, path, fmRead):
  ioError(path)

let c = count(f)
if not useStdin: close(f)

var parts: seq[string]
if wantL: parts.add($c.lines)
if wantW: parts.add($c.words)
if wantC: parts.add($c.bytes)
if not useStdin: parts.add(path)
echo parts.join(" ")
