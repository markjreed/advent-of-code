#!/usr/bin/env raku
unit sub MAIN($filename, :$debug = False);

my @board = $filename.IO.lines».comb».Array;

my $height = +@board; my $width = +@board[0];

my $changed = True;
while ($changed) {
    $changed = fill-in(True);
    $changed ||= fill-in(False);
}
say '';
if $debug {
    .join.say for @board;
}

my %base-costs = { 
    '|' => 2, '-' => 3, 'F' => 5, '7' => 7, 'L' => 11, 'J' => 13
};
my $total-cost = 0;
for @board.kv -> $i, @row {
    for @row.kv -> $j, $cell {
        if %base-costs{$cell}:exists {
            $total-cost += %base-costs{$cell} * (1 + $i + 1000 * $j);   
        }
    }
}
say $total-cost; # Part1

sub fill-in($ignore-dots) {
    my $changed = False;
    my %directions = {
        up    => { di => -1, dj =>  0, back => 'down'  },
        right => { di =>  0, dj =>  1, back => 'left'  },
        down  => { di =>  1, dj =>  0, back => 'up'    },
        left  => { di =>  0, dj => -1, back => 'right' },
    };

    my %connections = {
        '#' => [],
        '.' => «up right down left»,
        '|' => «up down»,
        '-' => «left right»,
        'F' => «right down»,
        '7' => «down left»,
        'L' => «up right»,
        'J' => «up left»
    }

    my $found-new = True;
    while $found-new {
        $found-new = False;
        for @board.kv -> $i, @row {
            for @row.kv -> $j, $cell {
                next unless $cell eq '.';
                my @connections;
                for %directions.kv -> $name, $data {
                    my ($ni,$nj) = $i + $data«di», $j+$data«dj»;
                    next if $ni < 0 || $nj < 0 || $ni >= $height || $nj >= $width;
                    my $neighbor = @board[$ni][$nj];
                    #if $i==7 && $j==1 { say "($i,$j): looking $name at ($ni,$nj)='$neighbor'" };
                    if $ignore-dots && $neighbor eq '.' {
                        #if $i==7 && $j==1 { say "skipping dot" }
                        next;
                    }
                    if $data«back» ∉ %connections{$neighbor} {
                        #if $i==7 && $j==1 {
                        #    say "back={$data«back»}, connections={%connections{$neighbor}}"
                        #}
                        next;
                    }
                    @connections.push: $name;
                }
                if +@connections == 2 {
                    $found-new = True;
                    $changed = True;
                    if !%connections.pairs.grep: -> (:$key, :$value) { Set($value) eqv Set(@connections) } {
                        die "no match!"
                    }
                    for %connections.pairs.grep: -> (:$key, :$value) { Set($value) eqv Set(@connections) } {
                        my ($key, $value) = .kv;
                        # say "setting to '$key'";
                        @board[$i][$j] = $key;
                    }
                 } elsif $i==7 && $j==1 {
                     say "($i,$j): @connections = {@connections}";
                 }

            }
        }
    }
    return $changed;
}
