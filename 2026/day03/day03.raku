#!/usr/bin/env raku
unit sub MAIN($filename);

my @map = $filename.IO.lines».comb;

my ($part1, $part2) »=» 0;

for ^(+@map-1) -> $i1 {
    for ^@map[$i1] -> $j1 {
        next unless @map[$i1][$j1] eq '#';
        for $i1..^+@map -> $i2 {
            my $di = $i2 - $i1;
            for ($j1+1)..^+@map[$i2] -> $j2 {
                next unless @map[$i2][$j2] eq '#';
                my $dj = $j2 - $j1;
                my $i3 = $i1 + $dj;
                my $j3 = $j1 - $di;
                next unless $i3 < @map && $j3 >= 0 && $j3 < @map[$i3] && @map[$i3][$j3] eq '#';
                my $i4 = $i2 + $dj;
                my $j4 = $j2 - $di;
                next unless $i4 < @map && $j4 >= 0 && $j4 < @map[$i4] && @map[$i4][$j4] eq '#';
                $part2++;
                $part1++ if $di == 0;
            }
        }
    }
}
say $part1;
say $part2;
