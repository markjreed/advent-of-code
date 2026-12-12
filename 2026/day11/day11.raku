#!/usr/bin/env raku
unit sub MAIN($filename);
use MONKEY-SEE-NO-EVAL;

my @program = $filename.IO.lines;
my $acc = run(2026, @program);
say $acc;

sub run($init, @program) {
    my $acc = $init;
    for @program {
        s:g/'acc'/\$acc/;
        EVAL $_;
    }
    return $acc;
}
