use strict; use warnings;
sub greet { return "Hello, $_[0]"; }
print greet("KHOEM"), "\n" unless caller;
1;
