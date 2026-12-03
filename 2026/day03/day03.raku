#!/usr/bin/env raku
unit sub MAIN($filename);

my @map = $filename.IO.lines».comb;

say +gather for ^+@map -> $i1 {
    for ^@map[$i1] -> $j1 {
        next unless @map[$i1][$j1] eq '#';
        for ($j1+1)..^+@map[$i1] -> $j2 {
            next unless @map[$i1][$j2] eq '#';
            my $side = $j2 - $j1;
            my $i2 = $i1 + $side;
            next if $i2 >= @map || $j2 >= @map[$i2];
            take 1 if @map[$i2][$j1] eq '#' && @map[$i2][$j2] eq '#';
        }
    }
}
