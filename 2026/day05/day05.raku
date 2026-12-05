#!/usr/bin/env raku
unit sub MAIN($filename);

my $display-value = 0;

sub octal() { $display-value .= &{(+$_).base(8)} }
sub bksp() { 
    if $display-value.chars == 1  {
        $display-value = 0;
    } else {
        $display-value .= chop;
    }
}

sub enter-digit($value) {
    if $display-value == 0 {
        $display-value = $value;
    } else {
        $display-value ~= $value;
    }
}
sub make-digit($value) { return sub { enter-digit($value); } }

sub multiply($value) { $display-value *= $value; }
sub make-multiply($value) { return sub { multiply($value); } }

sub divide($value) { $display-value div= $value; }
sub make-divide($value) { return sub { divide($value); } }

sub substitute($old, $new) { $display-value .= trans( $old => $new ); }
sub make-substitute($old, $new) { return sub { substitute($old, $new); } }

my @buttons = $filename.IO.lines[0].words;
my @options;
for @buttons  {
    when  /^ '[' (\d+) ']' $ /            { @options.push: make-digit($0); }
    when  /^ '[*' (\d+) ']' $ /           { @options.push: make-multiply($0); }
    when  /^ '[/' (\d+) ']' $ /           { @options.push: make-divide($0); }
    when  /^ '[' (\d+) '->' (\d+) ']' $ / { @options.push: make-substitute($0, $1); }
    when  '[oct]'                         { @options.push: &octal; }
    when  '[bksp]'                        { @options.push: &bksp; }
    default                               { die "Unrecognized button '$_'"; }
}

my %found = find-numbers(0, 3, {}, []);
say [+] %found.keys;
%found = find-numbers(0, Inf, {}, []);
say [+] %found.keys;

sub find-numbers($start, $steps, %found, $seq) {
    return %found if ($steps == Inf) && (%found{$start}:exists);
    %found{$start} = $seq;
    if $steps > 0 {
        for @options.kv -> $i, $option {
            $display-value = $start;
            $option.();
            if $display-value.chars <= 4 {
                find-numbers($display-value, $steps - 1, %found, (|$seq, @buttons[$i]));
            }
        }
    }
    return %found;
}
