#!/usr/bin/env ruby
# frozen_string_literal: true

# wcl: count lines, words and bytes (a small wc).

USAGE = <<~TEXT
  usage: wcl [-l] [-w] [-c] [FILE]
    -l  count lines
    -w  count words
    -c  count bytes
    -h  show this help
  With no option all three counts are printed.
  FILE defaults to standard input ("-" also means standard input).
TEXT

# Returns [lines, words, bytes] for an IO opened in binary mode.
def count(io)
  lines = words = bytes = 0
  in_word = false
  while (chunk = io.read(65_536))
    bytes += chunk.bytesize
    lines += chunk.count("\n")
    chunk.each_byte do |b|
      if b == 32 || (9..13).cover?(b)
        in_word = false
      elsif !in_word
        in_word = true
        words += 1
      end
    end
  end
  [lines, words, bytes]
end

want = { l: false, w: false, c: false }
path = nil
ARGV.each do |a|
  case a
  when '-h', '--help'
    print USAGE
    exit 0
  when '-l' then want[:l] = true
  when '-w' then want[:w] = true
  when '-c' then want[:c] = true
  else
    if a.length > 1 && a.start_with?('-')
      warn "error: unknown option #{a}"
      $stderr.print USAGE
      exit 2
    elsif path
      warn 'error: too many arguments'
      $stderr.print USAGE
      exit 2
    else
      path = a
    end
  end
end
want.each_key { |k| want[k] = true } unless want.value?(true)

use_stdin = path.nil? || path == '-'
begin
  if use_stdin
    $stdin.binmode
    counts = count($stdin)
  else
    counts = File.open(path, 'rb') { |f| count(f) }
  end
rescue SystemCallError, IOError
  warn "error: cannot read #{use_stdin ? 'standard input' : path}"
  exit 1
end

parts = []
parts << counts[0] if want[:l]
parts << counts[1] if want[:w]
parts << counts[2] if want[:c]
parts << path unless use_stdin
puts parts.join(' ')
