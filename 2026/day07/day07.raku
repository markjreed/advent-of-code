#!/usr/bin/env raku
unit sub MAIN($filename, *@targets);
@targets ||= «SHOVEL X»;

# An equation is (coefficients by name, constant): sum(coef * var) = constant.
my @eqs = [], [];   # axis 0 = first coordinate, axis 1 = second
my %seen;

for $filename.IO.lines.grep(*.trim.chars) -> $line {
    my $name = ($line ~~ /^ (<[A..Z]>+) /)[0].Str;
    %seen{$name} = True;
    given $line {
        when / 'at' \s+ (<[+-]>? \d+) ',' (<[+-]>? \d+) / {
            for ^2 -> $a {
                my %row; add-term(%row, $name, 1.FatRat);
                @eqs[$a].push: (%row, (+$/[$a]).FatRat);
            }
        } 
        when / (<[+-]> \d+) ',' (<[+-]> \d+) \s+ 'from' \s+ (<[A..Z]>+) / {
            my $from = ~$2;
            %seen{$from} = True;
            for ^2 -> $a {
                my %row; add-term(%row, $name, 1.FatRat); add-term(%row, $from, -1.FatRat);
                @eqs[$a].push: (%row, (+$/[$a]).FatRat);
            }
        }
        when / 'between' \s+ (<[A..Z]>+) \s+ 'and' \s+ (<[A..Z]>+) / {
            my ($left, $right) = ~$0, ~$1;
            %seen{$_} = True for $left, $right;
            for ^2 -> $a {
                my %row;
                add-term(%row, $name, 2.FatRat);
                add-term(%row, $left, -1.FatRat);
                add-term(%row, $right, -1.FatRat);
                @eqs[$a].push: (%row, 0.FatRat);
            }
        }
        default {
            note "Unparsed line: $line";
        }
    }
}

my @solutions = @eqs.map: { eliminate($_) };

for @targets -> $t {
    unless %seen{$t}:exists {
        say "$t: unknown name";
        next;
    }
    my ($i, $j) = resolve($t);
    if !$i.defined || !$j.defined {
        say "$t: undetermined";
    }
    else {
        say "$t is at $i,$j";
    }
}

sub add-term(%row, $name, $coeff) {
    %row{$name} = (%row{$name} // 0.FatRat) + $coeff;
    %row{$name}:delete if %row{$name} == 0;
}

# Perform Gaussian elimination on the equations
sub eliminate(@equations) {
    my %pivots;
    for @equations -> ($r, $k) {
        my %row = $r.clone;
        my $const = $k;
        # Substitute out existing pivots.
        for %pivots.keys -> $p {
            next unless %row{$p}:exists;
            my $f = %row{$p};
            my ($prow, $pconst) = %pivots{$p}.list;
            add-term(%row, $_, -$f * $prow{$_}) for $prow.keys;
            $const -= $f * $pconst;
        }
        unless %row {
            die "Inconsistent constraints (0 = $const)" if $const != 0;
            next;
        }
        my $p = %row.keys.sort.first;
        my $f = %row{$p};
        %row{$_} /= $f for %row.keys;
        $const /= $f;
        # Eliminate the new pivot from earlier pivot rows.
        for %pivots.keys -> $q {
            my ($qrow, $qconst) = %pivots{$q}.list;
            next unless $qrow{$p}:exists;
            my $g = $qrow{$p};
            my %new = $qrow.clone;
            add-term(%new, $_, -$g * %row{$_}) for %row.keys;
            %pivots{$q} = (%new, $qconst - $g * $const);
        }
        %pivots{$p} = (%row, $const);
    }
    %pivots;
}

sub resolve($name) {
    @solutions.map: -> %sol {
        my $entry = %sol{$name};
        $entry.defined && $entry[0].elems == 1 ?? $entry[1] !! Nil;
    }
}
