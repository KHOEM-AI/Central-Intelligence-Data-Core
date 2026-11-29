#!/usr/bin/env perl
# wcl: count lines, words and bytes (a small `wc`).
use strict;
use warnings;

sub usage {
    my ($fh) = @_;
    print {$fh} <<'USAGE';
usage: wcl [-l] [-w] [-c] [FILE]
  -l  count lines
  -w  count words
  -c  count bytes
  -h  show this help
With no option all three counts are printed.
FILE defaults to standard input ("-" also means standard input).
USAGE
}

my ($want_l, $want_w, $want_c, $path) = (0, 0, 0, undef);
for my $a (@ARGV) {
    if    ($a eq '-h' || $a eq '--help') { usage(\*STDOUT); exit 0 }
    elsif ($a eq '-l') { $want_l = 1 }
    elsif ($a eq '-w') { $want_w = 1 }
    elsif ($a eq '-c') { $want_c = 1 }
    elsif (length($a) > 1 && substr($a, 0, 1) eq '-') {
        print STDERR "error: unknown option $a\n";
        usage(\*STDERR);
        exit 2;
    }
    elsif (defined $path) {
        print STDERR "error: too many arguments\n";
        usage(\*STDERR);
        exit 2;
    }
    else { $path = $a }
}
$want_l = $want_w = $want_c = 1 unless $want_l || $want_w || $want_c;

my $use_stdin = !defined($path) || $path eq '-';
my $fh;
if ($use_stdin) {
    $fh = \*STDIN;
} else {
    open($fh, '<:raw', $path) or do {
        print STDERR "error: cannot read $path\n";
        exit 1;
    };
}
binmode($fh);

my ($lines, $words, $bytes, $in_word) = (0, 0, 0, 0);
while (1) {
    my $n = read($fh, my $buf, 65536);
    unless (defined $n) {
        print STDERR "error: read failed\n";
        exit 1;
    }
    last if $n == 0;
    $bytes += $n;
    $lines += ($buf =~ tr/\n//);
    for my $b (unpack 'C*', $buf) {
        if ($b == 32 || ($b >= 9 && $b <= 13)) {
            $in_word = 0;
        } elsif (!$in_word) {
            $in_word = 1;
            $words++;
        }
    }
}
close($fh) unless $use_stdin;

my @out;
push @out, $lines if $want_l;
push @out, $words if $want_w;
push @out, $bytes if $want_c;
my $line = join(' ', @out);
$line .= " $path" unless $use_stdin;
print "$line\n";
